
module MyModule::QualityMetricsDashboard {
    use aptos_framework::signer;
    
     /// Struct representing quality metrics for a dashboard
    struct QualityMetrics has store, key {
        total_score: u64,        // Total quality score accumulated
        metrics_count: u64,      // Number of metrics recorded
        average_score: u64,      // Running average of quality scores
        last_updated: u64,       // Timestamp of last update (simplified as u64)
    }
    
    /// Error codes
    const E_METRICS_NOT_EXISTS: u64 = 1;
    const E_INVALID_SCORE: u64 = 2;
    
    /// Function to initialize quality metrics dashboard for an account
    public fun initialize_dashboard(owner: &signer) {
        let metrics = QualityMetrics {
            total_score: 0,
            metrics_count: 0,
            average_score: 0,
            last_updated: 0,
        };
        move_to(owner, metrics);
    }
    
    /// Function to record a new quality metric score (0-100 scale)
    public fun record_quality_metric(
        owner: &signer, 
        score: u64, 
        timestamp: u64
    ) acquires QualityMetrics {
        // Validate score is within acceptable range (0-100)
        assert!(score <= 100, E_INVALID_SCORE);
        
        let owner_addr = signer::address_of(owner);
        assert!(exists<QualityMetrics>(owner_addr), E_METRICS_NOT_EXISTS);
        
        let metrics = borrow_global_mut<QualityMetrics>(owner_addr);
        
        // Update metrics
        metrics.total_score = metrics.total_score + score;
        metrics.metrics_count = metrics.metrics_count + 1;
        metrics.average_score = metrics.total_score / metrics.metrics_count;
        metrics.last_updated = timestamp;
    }
    
    /// Public view function to get current metrics (for reading dashboard data)
    #[view]
    public fun get_quality_metrics(owner_addr: address): (u64, u64, u64, u64) acquires QualityMetrics {
        assert!(exists<QualityMetrics>(owner_addr), E_METRICS_NOT_EXISTS);
        let metrics = borrow_global<QualityMetrics>(owner_addr);
        (metrics.total_score, metrics.metrics_count, metrics.average_score, metrics.last_updated)
    }
}