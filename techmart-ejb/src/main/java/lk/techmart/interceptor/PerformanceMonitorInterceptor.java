package lk.techmart.interceptor;

import jakarta.inject.Inject;
import jakarta.interceptor.AroundInvoke;
import jakarta.interceptor.InvocationContext;
import lk.techmart.bean.PerformanceMetricsRegistry;

public class PerformanceMonitorInterceptor {

    @Inject
    private PerformanceMetricsRegistry registry;

    @AroundInvoke
    public Object monitorPerformance(InvocationContext context) throws Exception {

        long startTime = System.currentTimeMillis();
        String methodName = context.getMethod().getName();
        String className = context.getTarget().getClass().getSimpleName();

        try{
            return context.proceed();
        }finally {
            long endTime = System.currentTimeMillis();
            long executionTime = endTime - startTime;

            System.out.println("⏱️ Performance Monitor Interceptor - " + className + "." + methodName + " executed in: " + executionTime + " ms");
            if (registry != null) {
                registry.recordExecution(className, methodName, executionTime);
            }
        }

    }

}
