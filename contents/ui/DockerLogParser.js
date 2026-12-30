.pragma library

// ------------------------------------------------------------------
// Docker log multiplexing parser
// ------------------------------------------------------------------

/*
 * Docker non-TTY log streams use 8-byte headers:
 *
 *   Byte 0:    stream type (0 = stdin, 1 = stdout, 2 = stderr)
 *   Bytes 1-3: reserved (zero)
 *   Bytes 4-7: payload length, unsigned big-endian integer
 *
 * The parser receives decoded HTTP response-body data from
 * UnixSocketBridge. HTTP chunk framing has already been removed.
 *
 * It handles:
 *   - Headers split across multiple incoming chunks.
 *   - Payloads split across multiple incoming chunks.
 *   - Multiple frames in a single incoming chunk.
 *   - TTY/plain-text log streams.
 *   - UTF-8 text split across incoming chunks.
 */

// ------------------------------------------------------------------
// Parser creation
// ------------------------------------------------------------------

function createParser() {
    return {
        buffer: "",
        mode: "detect",
        finished: false,
        maxFrameSize: 64 * 1024 * 1024
    };
}

// ------------------------------------------------------------------
// Convert incoming data to a byte-preserving JavaScript string
// ------------------------------------------------------------------

function toBinaryString(data) {
    if (data === null || data === undefined)
        return "";

    if (typeof data === "string")
        return data;

    // QByteArray values exposed to QML may provide toString().
    if (typeof data.toString === "function")
        return data.toString();

    return String(data);
}

// ------------------------------------------------------------------
// Convert UTF-8 bytes to JavaScript text
// ------------------------------------------------------------------

function decodeUtf8(binary) {
    if (!binary)
        return "";

    try {
        // Convert the byte-preserving string into UTF-8 text.
        return decodeURIComponent(escape(binary));
    } catch (error) {
        // Preserve the content if the payload contains invalid UTF-8.
        return binary;
    }
}

// ------------------------------------------------------------------
// Check Docker multiplex header
// ------------------------------------------------------------------

function hasDockerHeader(buffer, offset) {
    if (buffer.length - offset < 8)
        return false;

    const streamType = buffer.charCodeAt(offset);

    if (streamType > 2)
        return false;

    if (buffer.charCodeAt(offset + 1) !== 0 ||
        buffer.charCodeAt(offset + 2) !== 0 ||
        buffer.charCodeAt(offset + 3) !== 0) {
        return false;
    }

    return true;
}

// ------------------------------------------------------------------
// Read Docker frame payload length
// ------------------------------------------------------------------

function readFrameLength(buffer, offset) {
    return buffer.charCodeAt(offset + 4) * 16777216 +
           buffer.charCodeAt(offset + 5) * 65536 +
           buffer.charCodeAt(offset + 6) * 256 +
           buffer.charCodeAt(offset + 7);
}

// ------------------------------------------------------------------
// Emit plain-text data
// ------------------------------------------------------------------

function emitPlain(parser, callback) {
    if (!parser.buffer.length)
        return;

    const data = decodeUtf8(parser.buffer);

    parser.buffer = "";

    if (data.length)
        callback("stdout", data);
}

// ------------------------------------------------------------------
// Push incoming data into the parser
// ------------------------------------------------------------------

function push(parser, incomingData, callback) {
    if (!parser || parser.finished || !callback)
        return;

    const incoming = toBinaryString(incomingData);

    if (!incoming.length)
        return;

    parser.buffer += incoming;

    // --------------------------------------------------------------
    // Detect whether this is a multiplexed Docker stream or TTY text.
    // --------------------------------------------------------------

    if (parser.mode === "detect") {
        if (parser.buffer.length < 8)
            return;

        if (hasDockerHeader(parser.buffer, 0)) {
            parser.mode = "multiplexed";
        } else {
            parser.mode = "plain";
            emitPlain(parser, callback);
            return;
        }
    }

    // --------------------------------------------------------------
    // Plain TTY output.
    // --------------------------------------------------------------

    if (parser.mode === "plain") {
        emitPlain(parser, callback);
        return;
    }

    // --------------------------------------------------------------
    // Multiplexed Docker frames.
    // --------------------------------------------------------------

    while (parser.mode === "multiplexed") {
        if (parser.buffer.length < 8)
            return;

        if (!hasDockerHeader(parser.buffer, 0)) {
            // The stream no longer looks like a valid Docker frame.
            // Preserve remaining data rather than silently discarding it.
            parser.mode = "plain";
            emitPlain(parser, callback);
            return;
        }

        const streamType = parser.buffer.charCodeAt(0);
        const payloadLength = readFrameLength(parser.buffer, 0);

        if (payloadLength > parser.maxFrameSize) {
            parser.mode = "plain";
            emitPlain(parser, callback);
            return;
        }

        if (parser.buffer.length < 8 + payloadLength)
            return;

        const payload =
            parser.buffer.substring(8, 8 + payloadLength);

        parser.buffer =
            parser.buffer.substring(8 + payloadLength);

        if (payload.length) {
            const stream =
                streamType === 2 ? "stderr" : "stdout";

            callback(stream, decodeUtf8(payload));
        }

        if (!parser.buffer.length)
            return;
    }
}

// ------------------------------------------------------------------
// Finish parser
// ------------------------------------------------------------------

function finish(parser, callback) {
    if (!parser || parser.finished)
        return;

    parser.finished = true;

    if (!parser.buffer.length)
        return;

    // A complete Docker frame should have been consumed by push().
    // Any remaining bytes are preserved as plain output.
    emitPlain(parser, callback);
}

// ------------------------------------------------------------------
// Decode a complete one-shot Docker log response
// ------------------------------------------------------------------

function decodeComplete(input) {
    if (input === null || input === undefined)
        return "";

    const parser = createParser();
    let output = "";

    push(parser, input, function(stream, data) {
        output += data;
    });

    finish(parser, function(stream, data) {
        output += data;
    });

    return output;
}

// ------------------------------------------------------------------
// Log text -> rich text with level colouring.
// ------------------------------------------------------------------

// ------------------------------------------------------------------
// ANSI escape sequence -> HTML
// ------------------------------------------------------------------

function escapeHtml(s) {
    if (typeof s !== "string")
        s = String(s);

    return s
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;");
}

// ------------------------------------------------------------------
// ANSI colour palette
// ------------------------------------------------------------------

var ansiColors = [
    "#000000", // 0 Black
    "#cc3333", // 1 Red
    "#33aa33", // 2 Green
    "#ccaa33", // 3 Yellow
    "#3366cc", // 4 Blue
    "#aa33aa", // 5 Magenta
    "#33aaaa", // 6 Cyan
    "#cccccc", // 7 White

    "#666666", // 8 Bright black
    "#ff5555", // 9 Bright red
    "#55dd55", // 10 Bright green
    "#ffff55", // 11 Bright yellow
    "#5599ff", // 12 Bright blue
    "#ff55ff", // 13 Bright magenta
    "#55ffff", // 14 Bright cyan
    "#ffffff"  // 15 Bright white
];

// ------------------------------------------------------------------
// Convert ANSI 256-colour index to HTML colour
// ------------------------------------------------------------------

function ansi256Color(index) {
    index = Math.max(0, Math.min(255, index));

    if (index < 16)
        return ansiColors[index];

    if (index < 232) {
        index -= 16;

        var r = Math.floor(index / 36);
        var g = Math.floor((index % 36) / 6);
        var b = index % 6;

        var levels = [0, 95, 135, 175, 215, 255];

        return "rgb(" +
            levels[r] + "," +
            levels[g] + "," +
            levels[b] + ")";
    }

    var gray = 8 + (index - 232) * 10;

    return "rgb(" + gray + "," + gray + "," + gray + ")";
}

// ------------------------------------------------------------------
// ANSI formatting state
// ------------------------------------------------------------------

function createAnsiState() {
    return {
        foreground: "",
        background: "",
        bold: false,
        dim: false,
        italic: false,
        underline: false
    };
}

// ------------------------------------------------------------------
// Apply ANSI SGR formatting codes
// ------------------------------------------------------------------

function applyAnsiCodes(state, params) {
    var codes = params === "" ? [0] :
        params.split(";").map(function (value) {
            return value === "" ? 0 : parseInt(value, 10);
        });

    for (var i = 0; i < codes.length; i++) {
        var code = codes[i];

        if (isNaN(code))
            continue;

        // Reset
        if (code === 0) {
            state.foreground = "";
            state.background = "";
            state.bold = false;
            state.dim = false;
            state.italic = false;
            state.underline = false;
        }

        // Text attributes
        else if (code === 1) state.bold = true;
        else if (code === 2) state.dim = true;
        else if (code === 3) state.italic = true;
        else if (code === 4) state.underline = true;

        // Reset attributes
        else if (code === 22) {
            state.bold = false;
            state.dim = false;
        }
        else if (code === 23) state.italic = false;
        else if (code === 24) state.underline = false;

        // Standard foreground colours
        else if (code >= 30 && code <= 37)
            state.foreground = ansiColors[code - 30];

        // Default foreground
        else if (code === 39)
            state.foreground = "";

        // Bright foreground colours
        else if (code >= 90 && code <= 97)
            state.foreground = ansiColors[code - 90 + 8];

        // Standard background colours
        else if (code >= 40 && code <= 47)
            state.background = ansiColors[code - 40];

        // Default background
        else if (code === 49)
            state.background = "";

        // Bright background colours
        else if (code >= 100 && code <= 107)
            state.background = ansiColors[code - 100 + 8];

        // Extended foreground/background colours
        else if (code === 38 || code === 48) {
            var isForeground = code === 38;

            if (codes[i + 1] === 5 && i + 2 < codes.length) {
                var color256 = ansi256Color(codes[i + 2]);

                if (isForeground)
                    state.foreground = color256;
                else
                    state.background = color256;

                i += 2;
            }
            else if (codes[i + 1] === 2 && i + 4 < codes.length) {
                var rgb =
                    "rgb(" +
                    Math.max(0, Math.min(255, codes[i + 2])) + "," +
                    Math.max(0, Math.min(255, codes[i + 3])) + "," +
                    Math.max(0, Math.min(255, codes[i + 4])) +
                    ")";

                if (isForeground)
                    state.foreground = rgb;
                else
                    state.background = rgb;

                i += 4;
            }
        }
    }
}

// ------------------------------------------------------------------
// Generate HTML style from ANSI state
// ------------------------------------------------------------------

function ansiStyle(state, defaultColor) {
    var styles = [];

    var foreground = state.foreground || defaultColor;

    if (foreground)
        styles.push("color:" + foreground);

    if (state.background)
        styles.push("background-color:" + state.background);

    if (state.bold)
        styles.push("font-weight:bold");

    if (state.dim)
        styles.push("opacity:0.65");

    if (state.italic)
        styles.push("font-style:italic");

    if (state.underline)
        styles.push("text-decoration:underline");

    return styles.join(";");
}

// ------------------------------------------------------------------
// Remove ANSI control sequences for classification
// ------------------------------------------------------------------

function stripAnsi(text) {
    return text
        // OSC sequences
        .replace(/\x1b\][^\x07]*(?:\x07|\x1b\\)/g, "")
        // CSI sequences
        .replace(/\x1b\[[0-?]*[ -\/]*[@-~]/g, "")
        // Other two-character escape sequences
        .replace(/\x1b./g, "");
}

// ------------------------------------------------------------------
// Convert one line to HTML, preserving ANSI formatting
// ------------------------------------------------------------------

function ansiLineToHtml(line, state, defaultColor) {
    var result = "";

    // Match ANSI CSI sequences.
    var regex = /\x1b\[([0-?]*)([ -\/]*)([@-~])/g;

    var lastIndex = 0;
    var match;

    while ((match = regex.exec(line)) !== null) {
        var content = line.substring(lastIndex, match.index);

        if (content) {
            var escaped = escapeHtml(content);

            escaped = escaped.replace(
                /^( +)/,
                function (spaces) {
                    return new Array(spaces.length + 1).join("&nbsp;");
                }
            );

            var style = ansiStyle(state, defaultColor);

            result += style
                ? "<span style=\"" + style + "\">" + escaped + "</span>"
                : escaped;
        }

        // SGR formatting
        if (match[3] === "m") {
            applyAnsiCodes(state, match[1]);
        }

        // All other CSI sequences are terminal controls.
        // Examples: cursor movement and line clearing.

        lastIndex = regex.lastIndex;
    }

    // Remaining text
    var remaining = line.substring(lastIndex);

    if (remaining) {
        var escapedRemaining = escapeHtml(remaining);

        escapedRemaining = escapedRemaining.replace(
            /^( +)/,
            function (spaces) {
                return new Array(spaces.length + 1).join("&nbsp;");
            }
        );

        var remainingStyle = ansiStyle(state, defaultColor);

        result += remainingStyle
            ? "<span style=\"" + remainingStyle + "\">" +
                escapedRemaining + "</span>"
            : escapedRemaining;
    }

    return result;
}

// ------------------------------------------------------------------
// Log text -> rich text with ANSI and severity colouring
// ------------------------------------------------------------------

function logHtml(text, colors) {
    if (!text)
        return "";

    // Normalize line endings.
    text = text.replace(/\r\n/g, "\n");

    var lines = text.split("\n");

    if (lines.length && lines[lines.length - 1] === "")
        lines.pop();

    var state = createAnsiState();

    return lines.map(function (line) {
        var plainLine = stripAnsi(line);
        var defaultColor = "";

        // Existing severity-based colouring for plain logs.
        if (/\b(error|fatal|panic|exception|critical|failed?)\b/i.test(plainLine)) {
            defaultColor = colors.bad;
        }
        else if (/\bwarn(ing)?\b/i.test(plainLine)) {
            defaultColor = colors.warn;
        }
        else if (/^\s+at |^\s+File "|^Traceback/.test(plainLine)) {
            defaultColor = colors.dim;
        }

        return ansiLineToHtml(line, state, defaultColor);

    }).join("<br>");
}
