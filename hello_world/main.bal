import ballerina/http;

listener http:Listener httpListener = new (port = 8081);

service /hello on httpListener {

    resource function get .() returns string {
        return "Hello, World!";
    }
}
