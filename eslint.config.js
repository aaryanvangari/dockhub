module.exports = [
    {
        files: ["**/*.js"],

        languageOptions: {
            ecmaVersion: "latest",
            sourceType: "script",
        },

        processor: {
            preprocess(text) {
                return [text.replace(/^\.pragma\s+library\s*$/gm, "")];
            },

            postprocess(messages) {
                return messages[0];
            },
        },

        rules: {
            "no-unused-vars": "off",
            "no-undef": "error",
            "no-constant-condition": "error",
            "eqeqeq": "error",
            "prefer-const": "warn",
            "no-var": "error",
        },
    },
];