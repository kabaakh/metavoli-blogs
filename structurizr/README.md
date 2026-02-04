# Pragmatic Enterprise Risk Template (Structurizr DSL)

This template maps organizational accountability and digital dependence using the layers described in `enterpriseRisk.md`.

## Structure

- `workspace.dsl`: Main entry point.
- `model.dsl`: Defines Departments (`softwareSystem`), SaaS/PaaS (`container`), and Tools (`component`).
- `relationships.dsl`: Maps usage, service delivery, and "Influence/Trust" paths.
- `views.dsl`: Defines the diagrams (Landscape, Dept deep-dives, and Risk maps).

## Mapping Logic

| Layer | Structurizr Element | Example |
| :--- | :--- | :--- |
| **1. Departments** | `softwareSystem` | Finance, HR, Admin |
| **2. Services** | `container` | M365, ERP, Payroll Service |
| **3. Tools** | `component` | Excel, Teams, GitHub |
| **5. Influence** | Relationship Tags | `tag "Influence Path"` |

## How to use

1.  **Rename Departments**: In `model.dsl`, update the `softwareSystem` names to match your organization.
2.  **Add Tools**: Add `component` blocks inside the relevant `container` (SaaS/PaaS) for each department.
3.  **Identify High Risk**: Add `tags "High Risk"` to tools that handle stock-sensitive data or critical executive decisions.
4.  **Map Influence**: Use the `tag "Influence Path"` in `relationships.dsl` to show which tools feed information directly to leadership.

## Visualizing

Use the [Structurizr Lite](https://structurizr.com/help/lite) or the [Structurizr CLI](https://github.com/structurizr/cli) to render these files.

```bash
structurizr-cli push -workspace structurizr/workspace.dsl
```
