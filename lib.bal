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

public isolated function createHeapDumpAfterHeapSizeExceeds(string directory, decimal samplingIntervalInSeconds, int thresholdMB) {
    future<()> _ = start createHeapDumpAfterHeapSizeExceedsInner(java:fromString(directory), samplingIntervalInSeconds, thresholdMB);
}


isolated function createHeapDumpAfterHeapSizeExceedsInner(handle directory, decimal samplingIntervalInSeconds, int thresholdMB) {
    while true {
        int currentHeapMB = getCurrentHeapSizeMB();
        if (currentHeapMB > thresholdMB) {
            dump(directory);
        }
        runtime:sleep(samplingIntervalInSeconds);
    }
}
isolated function dump(handle directory) = @java:Method {
    name: "dump",
    'class: "HeapDump"
} external;

isolated function getCurrentHeapSizeMB() returns int = @java:Method {
    name: "getCurrentHeapSizeMB",
    'class: "HeapDump"
} external;
