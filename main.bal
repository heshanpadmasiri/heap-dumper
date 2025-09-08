import ballerina/io;
import ballerina/jballerina.java;

public function main() {
    io:println("Hello, World!");
    handle directory = java:fromString("heap_dump");
    dump(directory);
}


function dump(handle directory) = @java:Method {
    name: "dump",
    'class: "HeapDump"
} external;
