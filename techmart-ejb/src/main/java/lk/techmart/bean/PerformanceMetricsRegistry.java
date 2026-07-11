package lk.techmart.bean;

import jakarta.ejb.Singleton;
import jakarta.ejb.LocalBean;
import java.io.Serializable;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

@Singleton
@LocalBean
public class PerformanceMetricsRegistry implements Serializable {

    public static class Metric implements Serializable {
        private static final long serialVersionUID = 1L;
        
        private final AtomicInteger count = new AtomicInteger(0);
        private final AtomicLong totalTime = new AtomicLong(0);

        public void record(long duration) {
            count.incrementAndGet();
            totalTime.addAndGet(duration);
        }

        public int getCount() {
            return count.get();
        }

        public long getTotalTime() {
            return totalTime.get();
        }

        public double getAverageTime() {
            int currentCount = count.get();
            return currentCount == 0 ? 0.0 : (double) totalTime.get() / currentCount;
        }
    }

    private final Map<String, Metric> metrics = new ConcurrentHashMap<>();

    public void recordExecution(String className, String methodName, long durationMs) {
        String key = className + "." + methodName;
        metrics.computeIfAbsent(key, k -> new Metric()).record(durationMs);
    }

    public Map<String, Metric> getMetrics() {
        return metrics;
    }
    
    public void reset() {
        metrics.clear();
    }
}
