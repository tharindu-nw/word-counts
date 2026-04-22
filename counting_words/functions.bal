import ballerina/io;
import ballerina/log;

type JokeResponse record {
    string 'type;
    string setup;
    string punchline;
    int id;
};

function fetchAndWriteWord() returns error? {
    json jokeJson = check randomWordClient->get("/random_joke");
    JokeResponse jokeResponse = check jokeJson.cloneWithType(JokeResponse);
    string punchline = jokeResponse.punchline;
    check io:fileWriteString(wordsFilePath, punchline + "\n", io:APPEND);
    log:printInfo("Written punchline: " + punchline);
}
