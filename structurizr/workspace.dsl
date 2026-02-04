workspace "Generic Business Risk Map" "A pragmatic template for mapping organizational risk to digital tooling." {

    model {
        !include model.dsl
        !include relationships.dsl
    }

    views {
        !include views.dsl

        styles {
            element "Person" {
                shape Person
                background #08427b
                color #ffffff
            }
            element "Software System" {
                background #1168bd
                color #ffffff
            }
            element "SaaS" {
                shape RoundedBox
                background #438dd5
                color #ffffff
            }
            element "PaaS" {
                shape RoundedBox
                background #438dd5
                color #ffffff
            }
            element "Tool" {
                shape Component
                background #85bbf0
                color #000000
            }
            element "High Risk" {
                stroke #ff0000
                strokeWidth 3
            }
        }
    }
}
