import ballerina/http;

final http:Client randomWordClient = check new ("https://official-joke-api.appspot.com");
