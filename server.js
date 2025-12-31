const fs = require("fs");
const path = require("path");

const currentResourceName = GetCurrentResourceName();

function isCallerAllowed() {
    const caller = GetInvokingResource();
    return caller === currentResourceName;
}

function readDirectoryRecursive(dir) {
    let results = [];

    const list = fs.readdirSync(dir, { withFileTypes: true });

    for (const entry of list) {
        const fullPath = path.join(dir, entry.name);

        if (entry.isDirectory()) {
            results = results.concat(readDirectoryRecursive(fullPath));
        } else {
            results.push(fullPath);
        }
    }

    return results;
}

exports("fs", () => ({
    listDirectory(rootPath) {
        if (!isCallerAllowed()) return false;

        return readDirectoryRecursive(rootPath);
    },

    readFile(path) {
        if (!isCallerAllowed()) return false;
        
        return fs.readFileSync(path, "utf8");
    }
}));
