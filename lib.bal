import ballerina/jballerina.java;
import ballerina/lang.runtime;


public isolated function createHeapDump(string directory) {
    dump(java:fromString(directory));
}

public isolated function createHeapDumpWithInterval(string directory, decimal intervalInSeconds) {
    future<()> _ = start createHeapDumpWithIntervalInner(java:fromString(directory), intervalInSeconds);
}

isolated function createHeapDumpWithIntervalInner(handle directory, decimal intervalInSeconds) {
    while true {
        dump(directory);
        runtime:sleep(intervalInSeconds);
    }
}

isolated function dump(handle directory) = @java:Method {
    name: "dump",
    'class: "HeapDump"
} external;
