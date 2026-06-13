import http.server
import socketserver
import json

PORT = 8081

# Mock database of EC2 instances behind the Application Load Balancer
MOCK_INSTANCES = [
    {
        "id": "i-0a1b2c3d4e5f6789a",
        "ip": "10.0.10.45",
        "az": "us-east-1a",
        "cpu": "14%",
        "mem": "42%",
        "uptime": "12 days, 4h",
        "role": "Primary Web Server Node"
    },
    {
        "id": "i-0987654321fedcba0",
        "ip": "10.0.11.122",
        "az": "us-east-1b",
        "cpu": "18%",
        "mem": "39%",
        "uptime": "12 days, 3h",
        "role": "Secondary Web Server Node"
    }
]

# Track request count to simulate Round-Robin load balancing
request_counter = 0

class MockALBHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        # Log clean requests in terminal
        print(f"[ALB Request] - {args[0]} - Status: {args[1]}")

    def do_GET(self):
        global request_counter
        
        # Load-balancing logic: Alternate between Instance 1 and Instance 2
        instance = MOCK_INSTANCES[request_counter % 2]
        request_counter += 1
        
        self.send_response(200)
        self.send_header("Content-type", "text/html")
        self.end_headers()
        
        # Highly attractive, ultra-premium HTML dashboard with neon glows and glassmorphism CSS
        html_content = f"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Enterprise AWS Network Infrastructure Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&family=Space+Grotesk:wght@500;700&display=swap" rel="stylesheet">
    <style>
        :root {{
            --bg-color: #060913;
            --card-bg: rgba(13, 20, 38, 0.6);
            --border-color: rgba(0, 242, 254, 0.15);
            --primary-glow: linear-gradient(135deg, #00f2fe 0%, #4facfe 100%);
            --accent-green: #00ffaa;
            --accent-blue: #00c3ff;
            --accent-purple: #bd00ff;
            --text-main: #f3f4f6;
            --text-muted: #9ca3af;
        }}

        body {{
            margin: 0;
            padding: 0;
            font-family: 'Outfit', sans-serif;
            background-color: var(--bg-color);
            color: var(--text-main);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            overflow-x: hidden;
            background-image: 
                radial-gradient(at 10% 20%, rgba(0, 242, 254, 0.08) 0px, transparent 50%),
                radial-gradient(at 90% 80%, rgba(189, 0, 255, 0.08) 0px, transparent 50%);
        }}

        .container {{
            position: relative;
            z-index: 2;
            width: 100%;
            max-width: 900px;
            padding: 24px;
        }}

        .header {{
            text-align: center;
            margin-bottom: 30px;
        }}

        .header h1 {{
            font-family: 'Space Grotesk', sans-serif;
            font-size: 2.8rem;
            font-weight: 800;
            margin: 0 0 10px 0;
            letter-spacing: -0.03em;
            background: linear-gradient(135deg, #ffffff 30%, #00f2fe 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            text-shadow: 0 0 30px rgba(0, 242, 254, 0.2);
        }}

        .header p {{
            color: var(--text-muted);
            font-size: 1.15rem;
            margin: 0;
        }}

        .card {{
            background: var(--card-bg);
            border: 1px solid var(--border-color);
            border-radius: 28px;
            backdrop-filter: blur(25px);
            -webkit-backdrop-filter: blur(25px);
            padding: 40px;
            box-shadow: 0 25px 60px rgba(0, 0, 0, 0.6), inset 0 1px 0 rgba(255, 255, 255, 0.1);
            position: relative;
            overflow: hidden;
        }}

        .card::before {{
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--primary-glow);
        }}

        .status-container {{
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 35px;
        }}

        .status-badge {{
            display: inline-flex;
            align-items: center;
            gap: 10px;
            background: rgba(0, 255, 170, 0.08);
            border: 1px solid rgba(0, 255, 170, 0.3);
            color: var(--accent-green);
            padding: 8px 18px;
            border-radius: 50px;
            font-size: 0.85rem;
            font-weight: 600;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            box-shadow: 0 0 15px rgba(0, 255, 170, 0.1);
        }}

        .pulse-dot {{
            width: 8px;
            height: 8px;
            background: var(--accent-green);
            border-radius: 50%;
            display: inline-block;
            box-shadow: 0 0 8px var(--accent-green);
            animation: pulse-glow 2s infinite;
        }}

        @keyframes pulse-glow {{
            0% {{ transform: scale(0.9); opacity: 0.6; }}
            50% {{ transform: scale(1.2); opacity: 1; box-shadow: 0 0 12px var(--accent-green); }}
            100% {{ transform: scale(0.9); opacity: 0.6; }}
        }}

        .alb-routing-badge {{
            background: rgba(0, 195, 255, 0.08);
            border: 1px solid rgba(0, 195, 255, 0.3);
            color: var(--accent-blue);
            padding: 8px 18px;
            border-radius: 50px;
            font-size: 0.85rem;
            font-weight: 600;
            letter-spacing: 0.05em;
            text-transform: uppercase;
        }}

        .grid-primary {{
            display: grid;
            grid-template-columns: 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }}

        @media (min-width: 576px) {{
            .grid-primary {{
                grid-template-columns: repeat(3, 1fr);
            }}
        }}

        .grid-item {{
            background: rgba(255, 255, 255, 0.015);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: 20px;
            padding: 24px;
            text-align: left;
            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
            position: relative;
        }}

        .grid-item:hover {{
            background: rgba(0, 242, 254, 0.02);
            border-color: rgba(0, 242, 254, 0.3);
            transform: translateY(-4px);
        }}

        .grid-item .label {{
            font-size: 0.75rem;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.08em;
            margin-bottom: 8px;
            font-weight: 700;
        }}

        .grid-item .value {{
            font-size: 1.35rem;
            font-weight: 700;
            color: #ffffff;
            font-family: 'Space Grotesk', sans-serif;
        }}

        .grid-item .subtext {{
            font-size: 0.8rem;
            color: var(--text-muted);
            margin-top: 6px;
        }}

        /* Visual Routing Simulation Panel */
        .routing-panel {{
            background: rgba(0, 0, 0, 0.25);
            border: 1px solid rgba(255, 255, 255, 0.04);
            border-radius: 20px;
            padding: 24px;
            margin-top: 30px;
        }}

        .routing-title {{
            font-family: 'Space Grotesk', sans-serif;
            font-size: 1.1rem;
            font-weight: 700;
            margin: 0 0 16px 0;
            color: #ffffff;
            display: flex;
            align-items: center;
            gap: 8px;
        }}

        .routing-steps {{
            display: flex;
            flex-direction: column;
            gap: 12px;
            position: relative;
        }}

        .step {{
            display: flex;
            align-items: center;
            gap: 14px;
            font-size: 0.9rem;
        }}

        .step-num {{
            width: 24px;
            height: 24px;
            background: rgba(0, 242, 254, 0.1);
            border: 1px solid var(--accent-blue);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.75rem;
            font-weight: 700;
            color: var(--accent-blue);
        }}

        .step-num.active {{
            background: var(--accent-purple);
            border-color: var(--accent-purple);
            color: white;
            box-shadow: 0 0 10px rgba(189, 0, 255, 0.4);
        }}

        .step-text {{
            color: var(--text-muted);
        }}

        .step-text strong {{
            color: #ffffff;
        }}

        .footer-action {{
            text-align: center;
            margin-top: 35px;
            border-top: 1px solid rgba(255, 255, 255, 0.06);
            padding-top: 25px;
        }}

        .btn-refresh {{
            background: var(--primary-glow);
            border: none;
            color: #060913;
            font-family: 'Outfit', sans-serif;
            font-weight: 700;
            font-size: 0.95rem;
            padding: 12px 28px;
            border-radius: 50px;
            cursor: pointer;
            box-shadow: 0 8px 20px rgba(0, 242, 254, 0.3);
            transition: all 0.2s ease;
        }}

        .btn-refresh:hover {{
            box-shadow: 0 10px 25px rgba(0, 242, 254, 0.5);
            transform: scale(1.03);
        }}
    </style>
    <script>
        function refreshPage() {{
            window.location.reload();
        }}
    </script>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Enterprise Multi-Tier Architecture</h1>
            <p>AWS ALB & Auto Scaling Group Simulation Environment</p>
        </div>

        <div class="card">
            <div class="status-container">
                <div class="status-badge">
                    <span class="pulse-dot"></span>
                    ALB Status: Active
                </div>
                <div class="alb-routing-badge">
                    Route: Round-Robin
                </div>
            </div>

            <div class="grid-primary">
                <div class="grid-item">
                    <div class="label">Simulated Instance</div>
                    <div class="value">{instance["id"]}</div>
                    <div class="subtext">EC2 Tier: {instance["role"]}</div>
                </div>
                <div class="grid-item">
                    <div class="label">Private IP Address</div>
                    <div class="value">{instance["ip"]}</div>
                    <div class="subtext">Subnet: Private App Subnet</div>
                </div>
                <div class="grid-item">
                    <div class="label">Placement Zone</div>
                    <div class="value">{instance["az"]}</div>
                    <div class="subtext">Subnet: {instance["az"]} Region</div>
                </div>
            </div>

            <div class="grid-primary">
                <div class="grid-item">
                    <div class="label">Telemetry: CPU Load</div>
                    <div class="value" style="color: var(--accent-green);">{instance["cpu"]}</div>
                    <div class="subtext">CloudWatch Metric OK</div>
                </div>
                <div class="grid-item">
                    <div class="label">Telemetry: Memory</div>
                    <div class="value" style="color: var(--accent-blue);">{instance["mem"]}</div>
                    <div class="subtext">Unified CW Agent Stream</div>
                </div>
                <div class="grid-item">
                    <div class="label">Node Health state</div>
                    <div class="value" style="color: var(--accent-green);">HEALTHY</div>
                    <div class="subtext">Up: {instance["uptime"]}</div>
                </div>
            </div>

            <div class="routing-panel">
                <div class="routing-title">
                    ⚡ Live Packet Traversal Trace
                </div>
                <div class="routing-steps">
                    <div class="step">
                        <div class="step-num">1</div>
                        <div class="step-text">HTTP packet received at **Internet Gateway (IGW)**</div>
                    </div>
                    <div class="step">
                        <div class="step-num">2</div>
                        <div class="step-text">Traffic inspected by Public Subnet stateless **NACL rules** (Pass)</div>
                    </div>
                    <div class="step">
                        <div class="step-num">3</div>
                        <div class="step-text">Request targets **Application Load Balancer (ALB)** (Port 80 Ingress permitted)</div>
                    </div>
                    <div class="step">
                        <div class="step-num">4</div>
                        <div class="step-text">ALB applies Round-Robin calculation and forwards request to private node **{instance["id"]}**</div>
                    </div>
                    <div class="step">
                        <div class="step-num">5</div>
                        <div class="step-text">App security group verifies request source is the ALB SG, and replies to client</div>
                    </div>
                </div>
            </div>

            <div class="footer-action">
                <button class="btn-refresh" onclick="refreshPage()">Simulate Next Load Balancer Hit</button>
            </div>
        </div>
    </div>
</body>
</html>"""
        
        self.wfile.write(html_content.encode("utf-8"))

with socketserver.TCPServer(("", PORT), MockALBHandler) as httpd:
    print(f"=========================================================")
    print(f"Starting UPGRADED Mock ALB Server on Port {PORT}")
    print(f"URL: http://localhost:{PORT}")
    print(f"=========================================================")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nShutting down Mock Local ALB Environment.")
        httpd.server_close()
