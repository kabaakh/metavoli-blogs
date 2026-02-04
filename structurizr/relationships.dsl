# Direct Usage Relationships
ceo -> teamsAdmin "Communicates with board and leadership via"
ceo -> sharepointAdmin "Reviews sensitive strategy documents in"

cfo -> excelFinance "Performs stock-sensitive financial modeling in"
cfo -> powerpointFinance "Prepares board and investor presentations in"
cfo -> erp "Oversees financial records in"

chro -> records "Manages employee contracts in"
cto -> github "Oversees software supply chain in"

# Departmental Dependencies (Layer 2: Services)
finance -> admin "Provides financial reporting and decision support to"
people -> admin "Provides organization health and talent metrics to"
product -> admin "Delivers product updates and delivery roadmap to"

# "King's Ear" - Influence & Trust (Layer 5)
excelFinance -> ceo "Influences quarterly results and executive decisions via" {
    tags "Influence Path"
}
powerpointFinance -> ceo "Feeds information for board reporting via" {
    tags "Influence Path"
}

# Risk Vectors
excelFinance -> m365Finance "Stored and collaborated on within"
powerpointFinance -> m365Finance "Stored and collaborated on within"
m365Finance -> admin "Transports stock-sensitive information to"

# External Relationships
customer = person "Customer" "End user of the company's products"
customer -> k8s "Uses services running on"
