// Entry point for DirectAdmin / cPanel "Setup Node.js App" (Phusion Passenger)
const fs = require('fs');
const path = require('path');

const mainEntry = fs.existsSync(path.join(__dirname, 'dist', 'main.js'))
  ? './dist/main'
  : './dist/src/main';

require(mainEntry);
