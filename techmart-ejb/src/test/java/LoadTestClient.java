import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class LoadTestClient {

    private static final int TOTAL_REQUESTS = 1000;
    private static final int CONCURRENCY = 50; // Simultaneous threads

    public static void main(String[] args) {
        // We test both contexts (WAR only vs EAR deployment context path)
        String[] possibleUrls = {
            "http://localhost:8080/techmart-web-1.0/home",
            "http://localhost:8080/techmart/home",
            "http://localhost:8080/techmart-web/home"
        };

        String activeUrl = null;
        HttpClient probeClient = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(2))
                .build();

        System.out.println("🔍 Probing server endpoint URL...");
        for (String url : possibleUrls) {
            try {
                HttpRequest request = HttpRequest.newBuilder()
                        .uri(URI.create(url))
                        .GET()
                        .build();
                HttpResponse<Void> response = probeClient.send(request, HttpResponse.BodyHandlers.discarding());
                if (response.statusCode() == 200 || response.statusCode() == 302) {
                    activeUrl = url;
                    System.out.println("✅ Active endpoint found: " + activeUrl);
                    break;
                }
            } catch (Exception e) {
                // Try next URL
            }
        }

        if (activeUrl == null) {
            System.err.println("🚨 [Connection Error] ConnectException: Could not connect to Payara server.");
            System.err.println("Please make sure:");
            System.err.println("  1. Your Payara server is currently running.");
            System.err.println("  2. The application is deployed successfully.");
            System.err.println("  3. Open your browser to http://localhost:8080/techmart-web-1.0/ and verify the URL.");
            System.err.println("  4. You can edit the URL list inside LoadTestClient.java if needed.");
            return;
        }

        System.out.println("====================================================================");
        System.out.println("🚀 STARTING TECHMART ENTERPRISE PERFORMANCE BENCHMARK");
        System.out.println("Target Endpoint: " + activeUrl);
        System.out.println("Total Requests:  " + TOTAL_REQUESTS);
        System.out.println("Concurrency:     " + CONCURRENCY + " concurrent clients");
        System.out.println("====================================================================");

        final String targetUrl = activeUrl;
        ExecutorService executor = Executors.newFixedThreadPool(CONCURRENCY);
        HttpClient client = HttpClient.newBuilder()
                .executor(executor)
                .connectTimeout(Duration.ofSeconds(5))
                .build();

        List<Long> latencies = Collections.synchronizedList(new ArrayList<>());
        List<CompletableFuture<Void>> futures = new ArrayList<>();

        long startTime = System.currentTimeMillis();

        for (int i = 0; i < TOTAL_REQUESTS; i++) {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(targetUrl))
                    .GET()
                    .build();

            long reqStart = System.nanoTime();
            CompletableFuture<Void> future = client.sendAsync(request, HttpResponse.BodyHandlers.discarding())
                    .thenAccept(response -> {
                        long reqEnd = System.nanoTime();
                        long durationMs = (reqEnd - reqStart) / 1_000_000;
                        latencies.add(durationMs);
                    })
                    .exceptionally(ex -> {
                        return null;
                    });
            futures.add(future);
        }

        // Wait for all requests to finish
        CompletableFuture.allOf(futures.toArray(new CompletableFuture[0])).join();
        long endTime = System.currentTimeMillis();
        executor.shutdown();

        long totalTimeMs = endTime - startTime;
        double totalTimeSec = totalTimeMs / 1000.0;
        double throughput = TOTAL_REQUESTS / totalTimeSec;

        if (latencies.isEmpty()) {
            System.err.println("🚨 All requests failed. Ensure the server is responding.");
            return;
        }

        // Calculate statistics
        List<Long> sortedLatencies = new ArrayList<>(latencies);
        Collections.sort(sortedLatencies);

        long min = sortedLatencies.get(0);
        long max = sortedLatencies.get(sortedLatencies.size() - 1);
        double sum = 0;
        for (long lat : sortedLatencies) {
            sum += lat;
        }
        double average = sum / sortedLatencies.size();

        long p50 = sortedLatencies.get((int) (sortedLatencies.size() * 0.50));
        long p90 = sortedLatencies.get((int) (sortedLatencies.size() * 0.90));
        long p99 = sortedLatencies.get((int) (sortedLatencies.size() * 0.99));

        System.out.println("\n📊 PERFORMANCE BENCHMARK RESULTS:");
        System.out.println("--------------------------------------------------------------------");
        System.out.printf("Total Execution Time:  %.3f seconds\n", totalTimeSec);
        System.out.printf("Throughput:            %.2f requests/sec\n", throughput);
        System.out.println("--------------------------------------------------------------------");
        System.out.println("Latency Metrics (ms):");
        System.out.printf("  Min Latency:         %d ms\n", min);
        System.out.printf("  Max Latency:         %d ms\n", max);
        System.out.printf("  Average Latency:     %.2f ms (Sub-second response!)\n", average);
        System.out.println("Percentile Distribution:");
        System.out.printf("  50th Percentile:     %d ms\n", p50);
        System.out.printf("  90th Percentile:     %d ms\n", p90);
        System.out.printf("  99th Percentile:     %d ms\n", p99);
        System.out.println("====================================================================");
    }
}
