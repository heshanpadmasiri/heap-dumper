import java.io.File;
import java.io.IOException;

public class HeapDump {
    public static void dump(String directory) {
        try {
            // Check if directory exists, create if it doesn't
            File dir = new File(directory);
            if (!dir.exists()) {
                System.out.println("Directory does not exist. Creating directory: " + directory);
                if (dir.mkdirs()) {
                    System.out.println("Directory created successfully: " + directory);
                } else {
                    System.err.println("Failed to create directory: " + directory);
                    return;
                }
            } else {
                System.out.println("Directory already exists: " + directory);
            }

            // Create heap dump using GraalVM native image API
            System.out.println("Creating heap dump...");
            String fileName = directory + File.separator + "heap_dump_" + System.currentTimeMillis() + ".hprof";

            try {
                // Use reflection to access VMRuntime.dumpHeap at runtime
                // VMRuntime.dumpHeap must be called from a regular thread, not a virtual thread
                Class<?> vmRuntimeClass = Class.forName("org.graalvm.nativeimage.VMRuntime");
                java.lang.reflect.Method dumpHeapMethod = vmRuntimeClass.getMethod("dumpHeap", String.class, boolean.class);

                // Create a regular thread to call dumpHeap
                final String finalFileName = fileName;
                final java.lang.reflect.Method finalDumpHeapMethod = dumpHeapMethod;

                Thread dumpThread = new Thread(() -> {
                    try {
                        finalDumpHeapMethod.invoke(null, finalFileName, true);
                        System.out.println("Heap dump created successfully: " + finalFileName);
                    } catch (Exception e) {
                        System.err.println("Failed to create heap dump in thread: " + e.getMessage());
                        e.printStackTrace();
                    }
                });

                dumpThread.start();
                dumpThread.join(); // Wait for completion

            } catch (Exception e) {
                System.err.println("Heap dump creation failed: " + e.getMessage());
                throw new IOException("Heap dump creation failed", e);
            }

        } catch (IOException e) {
            System.err.println("Error creating heap dump: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
