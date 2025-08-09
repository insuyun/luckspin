from flask import Flask, render_template, request, jsonify
import numpy as np
from scipy import stats
import matplotlib.pyplot as plt
import io
import base64

app = Flask(__name__)

# Roulette numbers (0-36)
roulette_numbers = np.arange(37)
num_outcomes = len(roulette_numbers)

# Initial belief (prior probability)
prior_alpha = np.ones(num_outcomes)

# Roulette strategies
BLACK_NUMBERS = [2, 4, 6, 8, 10, 11, 13, 15, 17, 20, 22, 24, 26, 28, 29, 31, 33, 35]
RED_NUMBERS = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
ODD_NUMBERS = [1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35]
EVEN_NUMBERS = [2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36]

def update_posterior(priors, new_data):
    """
    Update posterior probability distribution based on new data.
    """
    counts = np.bincount(new_data, minlength=num_outcomes)
    posterior_alpha = priors + counts
    return posterior_alpha

def calculate_strategy_expected_value(probabilities):
    """
    Calculate expected value for each betting strategy.
    """
    # Bet amount (assuming $1 bet)
    bet_amount = 1
    
    # Calculate winning probabilities for each strategy
    black_prob = sum(probabilities[num] for num in BLACK_NUMBERS)
    red_prob = sum(probabilities[num] for num in RED_NUMBERS)
    odd_prob = sum(probabilities[num] for num in ODD_NUMBERS)
    even_prob = sum(probabilities[num] for num in EVEN_NUMBERS)
    
    # Expected value = (winning probability * payout) - (losing probability * bet)
    # For even money bets (1:1 payout)
    black_ev = (black_prob * bet_amount) - ((1 - black_prob) * bet_amount)
    red_ev = (red_prob * bet_amount) - ((1 - red_prob) * bet_amount)
    odd_ev = (odd_prob * bet_amount) - ((1 - odd_prob) * bet_amount)
    even_ev = (even_prob * bet_amount) - ((1 - even_prob) * bet_amount)
    
    return {
        'black': {'probability': black_prob, 'expected_value': black_ev},
        'red': {'probability': red_prob, 'expected_value': red_ev},
        'odd': {'probability': odd_prob, 'expected_value': odd_ev},
        'even': {'probability': even_prob, 'expected_value': even_ev}
    }

def generate_plot(probabilities, strategy_ev):
    """
    Generate probability distribution plot and strategy analysis.
    """
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(12, 10))
    
    # Main probability distribution
    ax1.plot(roulette_numbers, probabilities, 'r--', label='Predicted Probability')
    ax1.set_xlabel('Roulette Number')
    ax1.set_ylabel('Probability')
    ax1.set_title('Roulette Number Probability Distribution')
    ax1.legend()
    ax1.grid(True, alpha=0.3)
    
    # Strategy analysis
    strategies = list(strategy_ev.keys())
    probs = [strategy_ev[s]['probability'] for s in strategies]
    evs = [strategy_ev[s]['expected_value'] for s in strategies]
    
    x = np.arange(len(strategies))
    width = 0.35
    
    ax2.bar(x - width/2, probs, width, label='Winning Probability', color='skyblue')
    ax2.set_xlabel('Betting Strategy')
    ax2.set_ylabel('Probability')
    ax2.set_title('Strategy Analysis')
    ax2.set_xticks(x)
    ax2.set_xticklabels([s.capitalize() for s in strategies])
    ax2.legend()
    ax2.grid(True, alpha=0.3)
    
    # Add expected value annotations
    for i, ev in enumerate(evs):
        color = 'green' if ev > 0 else 'red'
        ax2.annotate(f'EV: {ev:.4f}', 
                    xy=(i, probs[i]), 
                    xytext=(0, 10),
                    textcoords='offset points',
                    ha='center',
                    color=color,
                    fontweight='bold')
    
    plt.tight_layout()
    
    # Save plot to base64
    img = io.BytesIO()
    plt.savefig(img, format='png', bbox_inches='tight', dpi=100)
    img.seek(0)
    plt.close()
    
    return base64.b64encode(img.getvalue()).decode()

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/calculate', methods=['POST'])
def calculate_probabilities():
    try:
        data = request.get_json()
        numbers = data.get('numbers', [])
        
        if not numbers:
            return jsonify({'error': 'No numbers provided.'}), 400
        
        # Convert strings to integers
        numbers = [int(n) for n in numbers if n.isdigit()]
        
        if not numbers:
            return jsonify({'error': 'No valid numbers found.'}), 400
        
        # Calculate probabilities
        current_alpha = update_posterior(prior_alpha, numbers)
        probabilities = stats.dirichlet.rvs(current_alpha, size=1000).mean(axis=0)
        
        # Calculate strategy expected values
        strategy_ev = calculate_strategy_expected_value(probabilities)
        
        # Generate plot
        plot_data = generate_plot(probabilities, strategy_ev)
        
        # Return results
        result = {
            'probabilities': probabilities.tolist(),
            'plot': plot_data,
            'input_numbers': numbers,
            'total_spins': len(numbers),
            'strategy_analysis': strategy_ev
        }
        
        return jsonify(result)
    
    except Exception as e:
        return jsonify({'error': f'Calculation error: {str(e)}'}), 500

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000) 