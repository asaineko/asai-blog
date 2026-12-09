import js from '@eslint/js';
import globals from 'globals';

export default [
  {
    ignores: ['static/assets/elm.js'],
  },
  js.configs.recommended,
  {
    files: ['static/assets/**/*.js'],
    languageOptions: {
      globals: globals.browser,
    },
  },
  {
    files: ['*.js'],
    languageOptions: {
      sourceType: 'module',
      globals: globals.node,
    },
  },
];
