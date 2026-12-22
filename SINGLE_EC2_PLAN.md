# Single EC2 deployment — deployed, verified and stopped

Verified project plan: FREE, ACTIVE; remaining credits USD 100; expiration 22 June 2027 (or earlier on credit exhaustion).

Proposed configuration:

- Region: ap-south-1
- Instance: one t3.micro (2 vCPU, 1 GiB RAM), Standard CPU credits to avoid surplus-credit charges
- Image: Amazon Linux 2023 x86_64, ami-0960c2f9139091f16
- Existing default VPC: vpc-0160673344647fd6c
- Subnet: subnet-060f6338f1584a5e8 (ap-south-1a)
- Root storage: 8 GiB encrypted gp3, delete on termination
- Require IMDSv2
- Public application: HTTP port 80; Flask bound to loopback; Express behind Nginx
- SSH restricted to the operator's current public IP; no public backend port
- No NAT gateway, load balancer, Elastic IP, paid AMI, or domain
- Stop after verifying the application and capturing evidence; retained EBS storage continues consuming credits

Cost checkpoint: compute, EBS storage, public IPv4, and applicable data transfer may consume credits. This is not an intrinsically free deployment. Do not upgrade the project to Paid Plan. Instance i-0900160fd7cf43ece was deployed, verified and stopped; see deployment/SINGLE_EC2.md.

Stopping releases the automatically assigned public IP; restarting can change the application URL. Stopped instances cannot serve the application. Preserve evidence and source locally for submission.
