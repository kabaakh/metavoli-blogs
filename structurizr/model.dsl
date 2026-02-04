# Layer 1: Departments (Organizational Building Blocks)
admin = softwareSystem "Administration & Management" "Executive leadership and general administration." {
    tags "Department"
    
    # Layer 2 & 3: Services (PaaS/SaaS) and Tools (Components)
    m365Admin = container "M365 Tenant" "Core collaboration and document management." "PaaS/SaaS" {
        tags "PaaS"
        teamsAdmin = component "Microsoft Teams" "Executive communication and crisis management." "Tool"
        outlookAdmin = component "Outlook" "Formal correspondence and board communications." "Tool"
        sharepointAdmin = component "SharePoint (Board Room)" "Sensitive board documents and strategy." "Tool"
    }
}

finance = softwareSystem "Finance Department" "Accountable for financial integrity and reporting." {
    tags "Department"

    m365Finance = container "M365 Tenant (Finance)" "Financial working documents and analysis." "PaaS/SaaS" {
        tags "PaaS"
        excelFinance = component "Excel" "Financial modeling and stock-sensitive data." "Tool" {
            tags "High Risk"
        }
        powerpointFinance = component "PowerPoint" "Investor relations and board presentations." "Tool"
    }

    erp = container "ERP System" "Core financial records and accounting." "SaaS" {
        tags "SaaS"
        ledger = component "General Ledger" "Primary record of financial transactions." "Tool"
        payroll = component "Payroll Module" "Salary processing and employee bank details." "Tool"
    }
}

people = softwareSystem "People & Culture" "Accountable for human resources and recruitment." {
    tags "Department"

    hcm = container "HR Management System" "Employee records and performance management." "SaaS" {
        tags "SaaS"
        recruitment = component "Recruitment Module" "Candidate data and background checks." "Tool"
        records = component "Employee Records" "Contracts and personal information." "Tool"
    }
}

product = softwareSystem "Product & Engineering" "Accountable for delivery of the company's value proposition." {
    tags "Department"

    cloud = container "Product Infrastructure" "Where the actual product runs." "PaaS" {
        tags "PaaS"
        k8s = component "Kubernetes Cluster" "Compute layer for services." "Tool"
        db = component "Production Database" "Customer data and transaction logs." "Tool"
    }

    devTools = container "Development Toolchain" "Software supply chain." "SaaS" {
        tags "SaaS"
        github = component "GitHub" "Source code and CI/CD pipelines." "Tool"
    }
}

# People (Roles) - Layer 1
ceo = person "CEO" "Chief Executive Officer"
cfo = person "CFO" "Chief Financial Officer"
chro = person "CHRO" "Chief Human Resources Officer"
cto = person "CTO" "Chief Technology Officer"
