workspace "Meridian" "Fictional API + MCP governance control plane. C4 as code: the context boundary is in the model, not in a slide." {

    !identifiers hierarchical

    model {
        apiOwner = person "API Owner" "Publishes OpenAPI documents and owns lifecycle of HTTP APIs."
        platformEngineer = person "Platform Engineer" "Registers MCP servers and reviews conformance findings."
        agentBuilder = person "Agent Builder" "Looks up allowed MCP servers before wiring a host."

        group "Governance control plane" {
            meridian = softwareSystem "Meridian" "Inventories OpenAPI contracts and MCP servers, records ownership, and runs conformance. Not on the request path." {
                tags "Meridian"

                console = container "Console" "Human UI for inventory, ownership, and findings." "TypeScript SPA"
                catalogApi = container "Catalog API" "Source of truth for inventory, ownership, and the context boundary." "Java 17, Spring Boot" {
                    inventoryController = component "Inventory Controller" "HTTP surface for register, update, and lookup." "Spring Web"
                    ownershipService = component "Ownership Service" "Owner, lifecycle, and classification for each catalog entry." "Spring"
                    boundaryGuard = component "Boundary Guard" "Rejects attempts to register a runtime (gateway, MCP host) as part of Meridian." "Spring"
                    specIngest = component "Spec Ingest" "Parses OpenAPI and MCP manifests; writes versioned blobs." "Spring"
                    catalogRepository = component "Catalog Repository" "Reads and writes catalog metadata." "Spring Data"
                    eventPublisher = component "Event Publisher" "Emits catalog.changed for asynchronous conformance." "Spring"
                }
                mcpRegistry = container "MCP Registry" "Catalog of MCP servers, tools, resources, and deny-lists. An MCP contract is not an OpenAPI document." "TypeScript"
                conformanceWorker = container "Conformance Worker" "Async OpenAPI diff and MCP manifest lint. Writes findings; does not block publish." "Java 17"
                catalogDb = container "Catalog Database" "Ownership, lifecycle, and finding metadata." "PostgreSQL" {
                    tags "Database"
                }
                specStore = container "Spec Store" "Versioned OpenAPI documents and MCP manifests." "S3-compatible" {
                    tags "ObjectStore"
                }
            }
        }

        group "Identity and sources" {
            idp = softwareSystem "Corporate IdP" "OIDC issuer. Meridian authenticates against it; Meridian is not an IdP." {
                tags "External"
            }
            specGit = softwareSystem "Spec Git" "Repositories that hold OpenAPI and MCP manifests. Source of versions, not runtime." {
                tags "External"
            }
        }

        group "Runtime — outside this context" {
            apiGateway = softwareSystem "API Gateway" "Routes live HTTP traffic. Out of Meridian. Cataloged, not owned." {
                tags "Runtime"
            }
            mcpHost = softwareSystem "MCP Host" "Agent runtime (Cursor, Claude Desktop, and the like). Executes tools. Out of Meridian." {
                tags "Runtime"
            }
            governedApis = softwareSystem "Governed HTTP APIs" "The services Meridian inventories. They are not Meridian." {
                tags "Governed"
            }
        }

        apiOwner -> meridian "Publishes specs and sets lifecycle"
        platformEngineer -> meridian "Registers MCP servers and reads findings"
        agentBuilder -> meridian "Lists allowed MCP servers"

        apiOwner -> meridian.console "Uses"
        platformEngineer -> meridian.console "Uses"
        agentBuilder -> meridian.console "Looks up allow-list"
        apiOwner -> meridian.catalogApi "Publishes via API" "HTTPS"
        platformEngineer -> meridian.mcpRegistry "Registers MCP contracts" "HTTPS"

        meridian.console -> meridian.catalogApi "Reads and writes catalog" "HTTPS"
        meridian.console -> meridian.mcpRegistry "Reads MCP inventory" "HTTPS"
        meridian.catalogApi -> meridian.catalogDb "Reads and writes metadata"
        meridian.catalogApi -> meridian.specStore "Stores spec versions"
        meridian.catalogApi -> meridian.conformanceWorker "Emits catalog.changed" "async" {
            tags "Async"
        }
        meridian.mcpRegistry -> meridian.catalogApi "Attaches MCP entries to the same ownership model" "HTTPS"
        meridian.mcpRegistry -> meridian.specStore "Stores MCP manifests"
        meridian.mcpRegistry -> meridian.catalogDb "Writes MCP metadata"
        meridian.conformanceWorker -> meridian.specStore "Reads versions to lint"
        meridian.conformanceWorker -> meridian.catalogDb "Writes findings"

        meridian -> idp "Validates tokens" "OIDC"
        meridian -> specGit "Reads contract versions" "HTTPS"
        meridian.catalogApi -> idp "Validates tokens" "OIDC"
        meridian.catalogApi -> specGit "Imports tagged specs" "HTTPS"
        meridian.mcpRegistry -> idp "Validates tokens" "OIDC"

        meridian -> governedApis "Catalogs; never invokes" {
            tags "Governs"
        }
        meridian -> mcpHost "Publishes allow-list; never executes tools" {
            tags "Governs"
        }
        meridian -> apiGateway "May record the gateway as an edge; does not route" {
            tags "Governs"
        }

        apiGateway -> governedApis "Routes live traffic" {
            tags "RuntimePath"
        }
        mcpHost -> governedApis "May call (host concern)" {
            tags "RuntimePath"
        }
        mcpHost -> meridian.mcpRegistry "Discovers allowed servers" "HTTPS"

        meridian.catalogApi.inventoryController -> meridian.catalogApi.boundaryGuard "Asks: is this entry in context?"
        meridian.catalogApi.inventoryController -> meridian.catalogApi.specIngest "Hands accepted payloads"
        meridian.catalogApi.inventoryController -> meridian.catalogApi.ownershipService "Binds owner and lifecycle"
        meridian.catalogApi.inventoryController -> meridian.catalogApi.eventPublisher "Publishes after write"
        meridian.catalogApi.ownershipService -> meridian.catalogApi.catalogRepository "Persists ownership"
        meridian.catalogApi.specIngest -> meridian.specStore "Writes versioned blobs"
        meridian.catalogApi.catalogRepository -> meridian.catalogDb "SQL"
        meridian.catalogApi.eventPublisher -> meridian.conformanceWorker "catalog.changed" "async" {
            tags "Async"
        }
        meridian.catalogApi.boundaryGuard -> meridian.catalogApi.catalogRepository "Reads existing classification"
        meridian.console -> meridian.catalogApi.inventoryController "HTTPS"
        apiOwner -> meridian.catalogApi.inventoryController "HTTPS"
    }

    views {
        systemContext meridian "system-context" {
            title "System context — Meridian"
            description "Governance is inside the group. Runtime is outside. Dashed 'governs' is catalog-only; dashed grey is live traffic Meridian does not own."
            include *
            autoLayout lr
        }

        container meridian "containers" {
            title "Containers — Meridian"
            description "Catalog API is the source of truth. MCP Registry is a sibling because an MCP contract is not an OpenAPI document. Neither container sits on the request path."
            include *
            autoLayout lr
        }

        component meridian.catalogApi "catalog-api-components" {
            title "Components — Catalog API"
            description "Boundary Guard is the context boundary in code: a gateway or MCP host can be related as governed, never as a Meridian container."
            include *
            autoLayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #0B3D4A
                color #ffffff
            }
            element "Meridian" {
                background #1F6F8B
                color #ffffff
            }
            element "Software System" {
                background #438496
                color #ffffff
            }
            element "External" {
                background #6B7C80
                color #ffffff
            }
            element "Runtime" {
                background #8A9196
                color #ffffff
            }
            element "Governed" {
                background #C4A35A
                color #1A1A1A
            }
            element "Container" {
                background #2E8A9A
                color #ffffff
            }
            element "Component" {
                background #3FA7B0
                color #ffffff
            }
            element "Database" {
                shape Cylinder
                background #0B3D4A
                color #ffffff
            }
            element "ObjectStore" {
                shape Folder
                background #0B3D4A
                color #ffffff
            }
            relationship "Governs" {
                dashed true
                color #1F6F8B
            }
            relationship "RuntimePath" {
                dashed true
                color #7A7A7A
            }
            relationship "Async" {
                dashed true
                color #2E8A9A
            }
        }
    }
}
