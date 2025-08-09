# 🎰 Roulette Probability Calculator

A web application that calculates roulette probabilities using Bayesian statistics and analyzes betting strategies.

## Features

- Roulette number (0-36) input and management
- Bayesian inference for probability distribution calculation
- Real-time graph generation and display
- Statistical information (total spins, highest/lowest probability)
- **NEW**: Betting strategy analysis with expected value calculation
  - Even/Odd betting
  - Red/Black betting
  - Expected value calculation for each strategy

## Installation and Execution

### Development Mode

#### 1. Install Dependencies

```bash
pip install -r requirements.txt
```

#### 2. Run Server

```bash
python3 app.py
```

#### 3. Access via Web Browser

```
http://localhost:5000
```

### Production Deployment with Nginx

#### 1. Configure Settings (Optional)

Copy the example configuration and modify it:

```bash
cp config.env.example config.env
nano config.env
```

Key configuration options:
- `APP_DIR`: Application directory (default: `/var/www/roulette`)
- `APP_USER`: User running the application (default: `www-data`)
- `DOMAIN_NAME`: Your domain name (default: `localhost`)
- `GUNICORN_WORKERS`: Number of worker processes (default: 3)

#### 2. Run Deployment Script

```bash
sudo ./deploy.sh
```

The deployment script will:
- Load configuration from `config.env` if it exists
- Copy application files to the configured directory
- Set up Python virtual environment
- Configure Nginx and Gunicorn services with your settings
- Start all services automatically

#### 3. Access Application

```
http://your-domain.com/roulette
```

**Note**: The application is only accessible via the `/roulette` path. All other URLs will return 404.

### Uninstallation

To completely remove the application:

```bash
sudo ./uninstall.sh
```

This will:
- Stop and disable all services
- Remove application files and virtual environment
- Remove Nginx configuration
- Remove systemd service file
- Clean up any remaining files

**Note**: The uninstall script will ask for confirmation before proceeding.

## Configuration

### Environment Variables

The application uses `config.env` for configuration. If the file doesn't exist, default values are used.

**Example config.env:**
```bash
# Application Configuration
APP_NAME=roulette
APP_DIR=/var/www/roulette
APP_USER=www-data
APP_GROUP=www-data

# Server Configuration
NGINX_PORT=80
GUNICORN_PORT=8000
GUNICORN_WORKERS=3

# Domain Configuration
DOMAIN_NAME=myapp.example.com

# Python Configuration
PYTHON_PATH=/var/www/roulette/venv/bin/python
GUNICORN_PATH=/var/www/roulette/venv/bin/gunicorn

# Static Files
STATIC_DIR=/var/www/roulette/static
```

### Custom Installation Path

To install in a different directory, modify `config.env`:

```bash
# Edit config.env
APP_DIR=/opt/myapp
DOMAIN_NAME=myapp.example.com
```

Then run the deployment script:

```bash
sudo ./deploy.sh
```

## Usage

1. **Number Input**: Enter roulette numbers from 0 to 36 and click "Add".
2. **Number Management**: Entered numbers are displayed as tags and can be individually deleted.
3. **Probability Calculation**: Click "Calculate Probability" to perform Bayesian inference.
4. **Results Review**: View the calculated probability distribution graph and strategy analysis.

## Betting Strategies

The application analyzes four main betting strategies:

- **Even**: Numbers 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36
- **Odd**: Numbers 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35
- **Black**: Numbers 2, 4, 6, 8, 10, 11, 13, 15, 17, 20, 22, 24, 26, 28, 29, 31, 33, 35
- **Red**: Numbers 1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36

## Expected Value Calculation

For each strategy, the application calculates:
- **Winning Probability**: Sum of probabilities for all numbers in the strategy
- **Expected Value**: (Winning Probability × Payout) - (Losing Probability × Bet)
- Assumes 1:1 payout ratio for even money bets

## Technology Stack

- **Backend**: Flask (Python)
- **Frontend**: HTML, CSS, JavaScript
- **Statistics**: NumPy, SciPy
- **Visualization**: Matplotlib
- **Production Server**: Gunicorn
- **Reverse Proxy**: Nginx

## Production Architecture

```
Internet → Nginx (Port 80) → Gunicorn (Port 8000) → Flask App
```

### URL Structure

- **Main Application**: `http://your-domain.com/roulette`
- **API Endpoint**: `http://your-domain.com/roulette/calculate`
- **Static Files**: `http://your-domain.com/roulette/static/`
- **Health Check**: `http://your-domain.com/roulette/health`
- **All Other URLs**: Return 404

### Service Management

```bash
# Check service status
sudo systemctl status gunicorn_roulette.service
sudo systemctl status nginx

# Restart services
sudo systemctl restart gunicorn_roulette.service
sudo systemctl restart nginx

# View logs
sudo journalctl -u gunicorn_roulette.service -f
sudo tail -f /var/log/nginx/access.log

# Update application
sudo cp -r /path/to/updated/files/* /var/www/roulette/
sudo systemctl restart gunicorn_roulette.service
```

## File Locations

After deployment, files are located at:
- **Application**: `/var/www/roulette/` (or configured `APP_DIR`)
- **Nginx Config**: `/etc/nginx/sites-available/roulette`
- **Service File**: `/etc/systemd/system/gunicorn_roulette.service`
- **Logs**: `/var/log/nginx/` and `journalctl -u gunicorn_roulette.service`

## Bayesian Inference Method

This application uses the conjugate relationship of Dirichlet-multinomial distribution for Bayesian inference:

1. **Prior Distribution**: Uniform probability assumption for each number (Dirichlet distribution)
2. **Observed Data**: Input roulette numbers
3. **Posterior Distribution**: Updated probability distribution reflecting observed data

## File Structure

```
luckyspin/
├── app.py                      # Flask web server
├── main.py                     # Original script
├── requirements.txt            # Python dependencies
├── README.md                  # Project description
├── nginx_roulette.conf        # Nginx configuration
├── gunicorn_roulette.service  # Systemd service file
├── deploy.sh                  # Deployment script
├── uninstall.sh               # Uninstall script
├── config.env                 # Configuration (created by user)
├── config.env.example         # Configuration template
├── templates/
│   └── index.html            # Web interface
└── static/                   # Static files (if any)
``` 