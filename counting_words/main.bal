import ballerina/file;
import ballerina/http;
import ballerina/io;
import ballerina/log;

listener http:Listener httpListener = new (port = 8090);
listener file:Listener fileListener = check new ({path: watchDirectory, recursive: false});

service /words on httpListener {

    resource function post 'start() returns StatusResponse|error {
        error? startResult = startScheduler();
        if startResult is error {
            log:printError("Failed to start scheduler", startResult);
            return startResult;
        }
        return {message: "Word fetching started"};
    }

    resource function post 'stop() returns StatusResponse|error {
        error? stopResult = stopScheduler();
        if stopResult is error {
            log:printError("Failed to stop scheduler", stopResult);
            return stopResult;
        }
        return {message: "Word fetching stopped"};
    }
}

service on fileListener {

    remote function onCreate(file:FileEvent fileEvent) {
        do {
            check processWordsFile(fileEvent.name);
        } on fail var e {
            log:printError("Error processing words file. ", e);
        }
    }

    remote function onModify(file:FileEvent fileEvent) {
        do {
            check processWordsFile(fileEvent.name);
        } on fail var e {
            log:printError("Error processing words file. ", e);
        }
    }
}

function processWordsFile(string filePath) returns error? {
    if !filePath.endsWith("words.txt") {
        return;
    }
    log:printInfo("Processing file: " + filePath);
    string fileContent = check io:fileReadString(filePath);
    string[] wordLines = re `\n`.split(fileContent.trim());
    map<int> letterCounts = {};
    foreach string wordLine in wordLines {
        string trimmedWord = wordLine.trim();
        if trimmedWord.length() == 0 {
            continue;
        }
        letterCounts[trimmedWord] = trimmedWord.length();
    }
    string outputContent = buildOutputContent(letterCounts);
    check io:fileWriteString(wordCountsFilePath, outputContent, io:OVERWRITE);
    log:printInfo("Updated wordcounts.txt");
}

function buildOutputContent(map<int> letterCounts) returns string {
    string result = "";
    string[] wordKeys = letterCounts.keys();
    foreach string wordKey in wordKeys {
        int letterCount = letterCounts.get(wordKey);
        result = result + wordKey + " - " + letterCount.toString() + "\n";
    }
    return result;
}
