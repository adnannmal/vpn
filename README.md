# Personal VPN Server with WireGuard

A self-hosted VPN project that demonstrates how to deploy a secure WireGuard server on a Linux cloud instance and connect a client device through an encrypted tunnel. The project includes a setup script, server configuration template, and client configuration template to make deployment easier and repeatable.

## Project Overview

This project was created to understand how a real VPN is deployed, configured, and tested at the network level. It focuses on setting up a WireGuard server, generating cryptographic keys, routing client traffic through the VPN tunnel, and using NAT/IP forwarding so the client can access the internet through the server.

The goal of the project is not just to install a VPN, but to show the networking concepts behind it, including tunneling, client-server authentication, firewall/NAT rules, routing, and DNS behavior.

## Features

- Deploys a WireGuard VPN server on Ubuntu/Linux
- Generates server and client private/public key pairs
- Creates a `wg0` WireGuard server interface
- Enables IPv4 forwarding for VPN traffic routing
- Applies NAT masquerading so client traffic can exit through the server
- Creates a reusable client configuration file
- Supports full-tunnel VPN routing using `AllowedIPs = 0.0.0.0/0`
- Includes template files for both server and client configurations

## Technologies Used

- WireGuard
- Linux / Ubuntu Server
- Bash scripting
- `wg` and `wg-quick`
- `iptables`
- IPv4 forwarding
- Cloud VPS networking

## Repository Structure

```text
VPN_Server-main/
├── README.md
├── configs/
│   ├── client-template.conf
│   └── server-template.conf
└── setup/
    └── setup-wireguard-server.sh
```

### File Descriptions

| File | Purpose |
|---|---|
| `setup/setup-wireguard-server.sh` | Installs WireGuard, generates keys, creates the server config, creates a client config, and starts the VPN service. |
| `configs/server-template.conf` | Example WireGuard server configuration using placeholder keys. |
| `configs/client-template.conf` | Example WireGuard client configuration using placeholder keys and server endpoint. |
| `README.md` | Project documentation and setup instructions. |

## How It Works

The VPN uses a WireGuard server running on a cloud Linux instance. A client device imports the generated WireGuard client configuration. When the tunnel is enabled, the client sends traffic through the encrypted VPN tunnel to the server.

The server then forwards the traffic to the internet using IP forwarding and NAT masquerading. Return traffic comes back to the server and is sent through the encrypted tunnel back to the client.

```text
Client Device
     |
     | Encrypted WireGuard Tunnel
     v
Cloud VPN Server
     |
     | NAT / IP Forwarding
     v
Internet
```

## Requirements

Before running the setup script, you need:

- Ubuntu-based Linux server
- Root or sudo access
- Public server IP address
- UDP port `51820` allowed in the cloud firewall/security group
- WireGuard client installed on your local device

Recommended server providers include DigitalOcean, Oracle Cloud, AWS Lightsail, Linode, or any VPS provider that supports Ubuntu and UDP firewall rules.

## Security Notes

- Do not commit real private keys to GitHub.
- Treat `client.conf` like a password because it contains the client private key.
- Use firewall rules to allow only the ports you need.
- Keep the server updated with security patches.
- Revoke or regenerate client keys if a device is lost or compromised.

## What I Learned

Through this project, I gained hands-on experience with VPN deployment, Linux networking, cloud firewall configuration, and secure client-server tunneling. I learned how WireGuard uses public/private key authentication, how traffic is routed through a VPN interface, and how NAT/IP forwarding allows a VPN client to access the internet through a remote server.

This project also helped me troubleshoot real networking issues such as failed handshakes, incorrect firewall rules, DNS failures, and routing problems.
