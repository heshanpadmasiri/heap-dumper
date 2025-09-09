import ballerina/jballerina.java;
import ballerina/lang.runtime;


# Creates a heap dump in the given directory.
#
# + directory - the directory to create the heap dump in
public isolated function createHeapDump(string directory) {
    dump(java:fromString(directory));
}

# Creates a heap dump in the given directory at the given interval.
#
# + directory - the directory to create the heap dump in
# + samplingRate - the rate at which to create the heap dump
public isolated function createHeapDumpWithInterval(string directory, decimal samplingRate) {
    future<()> _ = start createHeapDumpWithIntervalInner(java:fromString(directory), samplingRate);
}

isolated function createHeapDumpWithIntervalInner(handle directory, decimal intervalInSeconds) {
    while true {
        dump(directory);
        runtime:sleep(intervalInSeconds);
    }
}

# Creates a heap dump in the given directory if the heap size exceeds the given threshold.
#
# + directory - the directory to create the heap dump in
# + samplingIntervalInSeconds - the interval in seconds to check the heap size
# + thresholdMB - the threshold in MB at which to create the heap dump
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

# Gets the current heap size in MB.
#
# + return - the current heap size in MB
public isolated function getCurrentHeapSizeMB() returns int = @java:Method {
    name: "getCurrentHeapSizeMB",
    'class: "HeapDump"
} external;
