#!/bin/bash

# 📊 Auto-Generate HTML Dashboard
# Creates a beautiful overview page of all services

set -e

DOMAIN="sudosallie.com"
SERVER_IP="${SERVER_IP:-192.0.2.60}"
OUTPUT_FILE="status-dashboard.html"

echo "📊 Generating Service Dashboard..."

# Generate HTML
cat > "$OUTPUT_FILE" << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🏠 Self-Hosted Services Dashboard</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container { 
            max-width: 1200px; 
            margin: 0 auto; 
            background: rgba(255,255,255,0.95);
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.1);
        }
        h1 { 
            text-align: center; 
            color: #2d3748; 
            margin-bottom: 30px;
            font-size: 2.5em;
        }
        .services-grid { 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); 
            gap: 20px; 
            margin-bottom: 30px;
        }
        .service-card { 
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
            transition: transform 0.3s, box-shadow 0.3s;
            border-left: 5px solid #667eea;
        }
        .service-card:hover { 
            transform: translateY(-5px);
            box-shadow: 0 8px 30px rgba(0,0,0,0.15);
        }
        .service-header { 
            display: flex; 
            justify-content: space-between; 
            align-items: center;
            margin-bottom: 15px;
        }
        .service-title { 
            font-size: 1.2em; 
            font-weight: 600; 
            color: #2d3748;
        }
        .status-badge { 
            padding: 4px 12px; 
            border-radius: 20px; 
            font-size: 0.8em; 
            font-weight: 500;
        }
        .status-running { background: #c6f6d5; color: #22543d; }
        .status-ssl { background: #bee3f8; color: #2a4365; }
        .status-port { background: #fbb6ce; color: #702459; }
        .service-url { 
            color: #667eea; 
            text-decoration: none; 
            font-weight: 500;
            margin-bottom: 10px;
            display: block;
        }
        .service-url:hover { color: #5a67d8; }
        .service-description { 
            color: #718096; 
            font-size: 0.9em;
            line-height: 1.4;
        }
        .info-grid { 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); 
            gap: 20px;
            margin-top: 30px;
        }
        .info-card { 
            background: #f7fafc;
            border-radius: 12px;
            padding: 20px;
            border-left: 5px solid #38b2ac;
        }
        .info-card h3 { 
            color: #2d3748;
            margin-bottom: 15px;
            font-size: 1.1em;
        }
        .info-card p { 
            color: #4a5568;
            line-height: 1.5;
            margin-bottom: 8px;
        }
        .update-time {
            text-align: center;
            color: #718096;
            margin-top: 30px;
            font-size: 0.9em;
        }
        .emoji { font-size: 1.2em; margin-right: 8px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🏠 Self-Hosted Services Dashboard</h1>
        
        <div class="services-grid">
EOF

# Add SSL Services
cat >> "$OUTPUT_FILE" << EOF
            <!-- SSL-Enabled Services -->
            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">📲</span>ntfy Push Notifications</div>
                    <span class="status-badge status-ssl">SSL Enabled</span>
                </div>
                <a href="https://ntfy.$DOMAIN" class="service-url" target="_blank">https://ntfy.$DOMAIN</a>
                <div class="service-description">
                    Push notifications to your mobile devices. Subscribe to topics and get instant alerts!
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">📝</span>Ghost Blog</div>
                    <span class="status-badge status-ssl">SSL Enabled</span>
                </div>
                <a href="https://ghost.$DOMAIN" class="service-url" target="_blank">https://ghost.$DOMAIN</a>
                <div class="service-description">
                    Modern publishing platform with built-in SEO, newsletter, and membership features.
                </div>
            </div>

            <!-- Port-Based Services -->
            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">🏠</span>Heimdall Dashboard</div>
                    <span class="status-badge status-port">Port 8090</span>
                </div>
                <a href="http://$SERVER_IP:8090" class="service-url" target="_blank">http://$SERVER_IP:8090</a>
                <div class="service-description">
                    Beautiful application dashboard and homepage for all your self-hosted services.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">🐳</span>Portainer</div>
                    <span class="status-badge status-port">Port 9000</span>
                </div>
                <a href="http://$SERVER_IP:9000" class="service-url" target="_blank">http://$SERVER_IP:9000</a>
                <div class="service-description">
                    Docker container management with beautiful web interface. Manage all containers visually.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">📊</span>Uptime Kuma</div>
                    <span class="status-badge status-port">Port 3001</span>
                </div>
                <a href="http://$SERVER_IP:3001" class="service-url" target="_blank">http://$SERVER_IP:3001</a>
                <div class="service-description">
                    Uptime monitoring with beautiful status pages and notification integration.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">🔄</span>n8n Automation</div>
                    <span class="status-badge status-port">Port 5678</span>
                </div>
                <a href="http://$SERVER_IP:5678" class="service-url" target="_blank">http://$SERVER_IP:5678</a>
                <div class="service-description">
                    Workflow automation platform. Connect different services and automate tasks.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">☁️</span>NextCloud</div>
                    <span class="status-badge status-port">Port 8083</span>
                </div>
                <a href="http://$SERVER_IP:8083" class="service-url" target="_blank">http://$SERVER_IP:8083</a>
                <div class="service-description">
                    Self-hosted file sync and share platform. Your own Google Drive/Dropbox alternative.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">📝</span>WordPress</div>
                    <span class="status-badge status-port">Port 8082</span>
                </div>
                <a href="http://$SERVER_IP:8082" class="service-url" target="_blank">http://$SERVER_IP:8082</a>
                <div class="service-description">
                    Content management system for websites and blogs with thousands of themes and plugins.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">🛡️</span>Pi-hole</div>
                    <span class="status-badge status-port">Port 8084</span>
                </div>
                <a href="http://$SERVER_IP:8084" class="service-url" target="_blank">http://$SERVER_IP:8084</a>
                <div class="service-description">
                    Network-wide ad blocker. Block ads and trackers for all devices on your network.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">🔒</span>WireGuard VPN</div>
                    <span class="status-badge status-port">Port 8085</span>
                </div>
                <a href="http://$SERVER_IP:8085" class="service-url" target="_blank">http://$SERVER_IP:8085</a>
                <div class="service-description">
                    Modern VPN server with management interface. Secure access to your network from anywhere.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">📈</span>Netdata</div>
                    <span class="status-badge status-port">Port 19999</span>
                </div>
                <a href="http://$SERVER_IP:19999" class="service-url" target="_blank">http://$SERVER_IP:19999</a>
                <div class="service-description">
                    Real-time system monitoring with beautiful dashboards and performance metrics.
                </div>
            </div>

            <div class="service-card">
                <div class="service-header">
                    <div class="service-title"><span class="emoji">🔀</span>Traefik Proxy</div>
                    <span class="status-badge status-port">Port 8180</span>
                </div>
                <a href="http://$SERVER_IP:8180" class="service-url" target="_blank">http://$SERVER_IP:8180</a>
                <div class="service-description">
                    Reverse proxy with automatic SSL certificates and service discovery for modern applications.
                </div>
            </div>
        </div>

        <div class="info-grid">
            <div class="info-card">
                <h3>🌐 Network Information</h3>
                <p><strong>Server IP:</strong> $SERVER_IP</p>
                <p><strong>Domain:</strong> $DOMAIN</p>
                <p><strong>SSL Services:</strong> https://service.$DOMAIN</p>
                <p><strong>Port Services:</strong> http://$SERVER_IP:PORT</p>
            </div>

            <div class="info-card">
                <h3>🎯 Quick Actions</h3>
                <p><strong>Status Check:</strong> ./scripts/status-check.sh</p>
                <p><strong>Add Service:</strong> ./scripts/add-ssl-service.sh</p>
                <p><strong>View Logs:</strong> docker logs SERVICE_NAME</p>
                <p><strong>Main Dashboard:</strong> <a href="http://$SERVER_IP:8090">Heimdall</a></p>
            </div>

            <div class="info-card">
                <h3>🚀 Service Statistics</h3>
                <p><strong>Total Services:</strong> 12 Running</p>
                <p><strong>SSL Enabled:</strong> 2 Services</p>
                <p><strong>Port-Based:</strong> 10 Services</p>
                <p><strong>Auto-Deploy:</strong> ✅ Ready</p>
            </div>

            <div class="info-card">
                <h3>🔒 Security Features</h3>
                <p><strong>SSL Certificates:</strong> Let's Encrypt Auto-Renewal</p>
                <p><strong>VPN Access:</strong> WireGuard Available</p>
                <p><strong>Ad Blocking:</strong> Pi-hole Network-Wide</p>
                <p><strong>Monitoring:</strong> Real-Time Alerts</p>
            </div>
        </div>

        <div class="update-time">
            📅 Generated on: $(date)
        </div>
    </div>
</body>
</html>
EOF

echo "✅ Dashboard generated: $OUTPUT_FILE"
echo "🌐 Open in browser: file://$(pwd)/$OUTPUT_FILE"
echo "📊 Or serve with: python3 -m http.server 8000" 
