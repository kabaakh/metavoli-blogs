# 1. System Landscape: The "Big Picture" of the Organization
systemLandscape "OrganizationLandscape" "A high-level view of the departments and their relationships." {
    include *
    autoLayout lr
}

# 2. Finance Department View: Deep Dive into Tooling and Risk
container finance "FinanceTooling" "The digital toolbox of the Finance Department." {
    include *
    autoLayout tb
}

# 3. Product & Engineering View
container product "ProductTooling" "The digital toolbox of the Product/Engineering Department." {
    include *
    autoLayout tb
}

# 4. Administration View
container admin "AdminTooling" "The digital toolbox of the Executive Leadership." {
    include *
    autoLayout tb
}

# 5. People & Culture View
container people "PeopleTooling" "The digital toolbox of HR and Recruitment." {
    include *
    autoLayout tb
}

# 6. Risk & Influence View (Layer 5/6)
# This view highlights the "King's Ear" paths
systemContext admin "RiskMap" "Visualizing influence paths and proximity to decision making." {
    include ->admin
    include admin->
    include "tag:Influence Path"
    autoLayout tb
}
