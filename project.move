module MyModule::RoadInfrastructure {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Project status constants
    const STATUS_PROPOSED: u8 = 0;
    const STATUS_APPROVED: u8 = 1;
    const STATUS_IN_PROGRESS: u8 = 2;
    const STATUS_COMPLETED: u8 = 3;

    /// Struct representing a road infrastructure project
    struct RoadProject has store, key {
        project_name: vector<u8>,     // Name of the road project
        developer: address,           // Developer/contractor address
        builder: address,             // Builder/construction company address
        total_funds: u64,            // Total funding raised
        funding_goal: u64,           // Required funding amount
        status: u8,                  // Current project status
        authority_verified: bool,    // Verification status by authorities
        progress_percentage: u8,     // Project completion percentage (0-100)
    }

    /// Function to create a new road project (only authorities can verify)
    public fun create_road_project(
        authority: &signer,
        project_name: vector<u8>,
        developer: address,
        builder: address,
        funding_goal: u64
    ) {
        let project = RoadProject {
            project_name,
            developer,
            builder,
            total_funds: 0,
            funding_goal,
            status: STATUS_PROPOSED,
            authority_verified: true,    // Marked as verified since created by authority
            progress_percentage: 0,
        };
        move_to(authority, project);
    }

    /// Function to fund project and update progress status
    public fun fund_and_update_progress(
        funder: &signer,
        project_owner: address,
        amount: u64,
        new_status: u8,
        progress_percentage: u8
    ) acquires RoadProject {
        let project = borrow_global_mut<RoadProject>(project_owner);
        
        // Only allow updates if project is authority verified
        assert!(project.authority_verified, 1);
        
        // Transfer funding
        let contribution = coin::withdraw<AptosCoin>(funder, amount);
        coin::deposit<AptosCoin>(project_owner, contribution);
        
        // Update project details
        project.total_funds = project.total_funds + amount;
        project.status = new_status;
        project.progress_percentage = progress_percentage;
    }
}