# Architecture — Before & After Change Set (`lab-web-iac`)

## Before (`templates/network.yaml`)

```mermaid
flowchart TB
    IGW["InternetGateway"] --> GA["VPCGatewayAttachment"]
    VPC["LabVpc (10.20.0.0/16)"] --> Subnet["PublicSubnet (10.20.1.0/24)"]
    VPC --> RT["PublicRouteTable"]
    RT --> Route["DefaultPublicRoute (0.0.0.0/0 -> IGW)"]
    Subnet --> Assoc["SubnetRouteTableAssociation"]
    RT --> Assoc
```

## After Change Set `add-web-server-v1` (`templates/web-server.yaml`)

```mermaid
flowchart TB
    VPC["LabVpc"] --> SG["WebServerSecurityGroup (TCP :80)"]
    VPC --> Subnet["PublicSubnet"]
    Role["WebServerRole (AmazonSSMManagedInstanceCore)"] --> Prof["WebServerInstanceProfile"]
    SG --> EC2["WebServerInstance (EC2 + Apache)"]
    Prof --> EC2
    Subnet --> EC2
```

## Resource References & Dependencies
- `!Ref` links `LabVpc`, `PublicSubnet`, `PublicRouteTable`, `WebServerSecurityGroup`, and `WebServerRole`.
- `!GetAtt WebServerInstance.PublicIp` and `!Sub` expose `PublicIp` and `WebServerUrl` in `Outputs`.
- `DependsOn: GatewayAttachment` ensures the IGW is attached before creating `0.0.0.0/0`.
- `DependsOn: DefaultPublicRoute` ensures routing exists before EC2 boots and runs `UserData` (`dnf install`).
