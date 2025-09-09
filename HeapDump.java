import java.io.File;
import java.io.IOException;
import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;

public class HeapDump {
    private static final java.util.UUID MACHINE_ID = java.util.UUID.randomUUID();

    /**
     * Detect if we're running in a GraalVM native image
     */
    private static boolean isRunningInNativeImage() {
        try {
            // Try to access VMRuntime class - only available in native image
            Class.forName("org.graalvm.nativeimage.VMRuntime");
            return true;
        } catch (ClassNotFoundException e) {
            return false;
        }
    }

    /**
     * Get current heap size in MB
     * Works in both JVM and GraalVM native image
     *
     * @return Current heap size in megabytes
     */
    public static int getCurrentHeapSizeMB() {
        MemoryMXBean memoryBean = ManagementFactory.getMemoryMXBean();
        MemoryUsage heapUsage = memoryBean.getHeapMemoryUsage();
        return (int) (heapUsage.getUsed() / (1024 * 1024));
    }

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
            String fileName = directory + File.separator + "heap_dump_" + MACHINE_ID + "_" + System.currentTimeMillis()
                    + ".hprof";

            // Detect if we're running in GraalVM native image
            boolean isNativeImage = isRunningInNativeImage();

            if (isNativeImage) {
                System.out.println("Running in GraalVM native image - using VMRuntime.dumpHeap()");
                try {
                    // Use reflection to access VMRuntime.dumpHeap at runtime
                    // VMRuntime.dumpHeap must be called from a regular thread, not a virtual thread
                    Class<?> vmRuntimeClass = Class.forName("org.graalvm.nativeimage.VMRuntime");
                    java.lang.reflect.Method dumpHeapMethod = vmRuntimeClass.getMethod("dumpHeap", String.class,
                            boolean.class);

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
                    System.err.println("Native image heap dump creation failed: " + e.getMessage());
                    throw new IOException("Heap dump creation failed", e);
                }
            } else {
                System.out.println("Running in regular JVM - using JMX HotSpotDiagnosticMXBean");
                try {
                    // Use JMX approach for regular JVM
                    Class<?> managementFactoryClass = Class.forName("java.lang.management.ManagementFactory");
                    Class<?> hotSpotDiagnosticMXBeanClass = Class.forName("com.sun.management.HotSpotDiagnosticMXBean");

                    java.lang.reflect.Method getPlatformMXBeanMethod = managementFactoryClass
                            .getMethod("getPlatformMXBean", Class.class);
                    Object bean = getPlatformMXBeanMethod.invoke(null, hotSpotDiagnosticMXBeanClass);

                    java.lang.reflect.Method dumpHeapMethod = hotSpotDiagnosticMXBeanClass.getMethod("dumpHeap",
                            String.class, boolean.class);
                    dumpHeapMethod.invoke(bean, fileName, true);

                    System.out.println("Heap dump created successfully: " + fileName);
                } catch (Exception e) {
                    System.err.println("JMX heap dump creation failed: " + e.getMessage());
                    throw new IOException("Heap dump creation failed", e);
                }
            }

        } catch (IOException e) {
            System.err.println("Error creating heap dump: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
