import "@hotwired/turbo-rails"
import "controllers"

let currentOddId = null;
let currentOddValue = null;
let currentOddName = null;
let currentEventName = null;

let oddsUpdateCountdown = 5;
let nextEventTime = null;

function initializeTimers(nextEventStartTime) {
  if (nextEventStartTime) {
    nextEventTime = new Date(nextEventStartTime);
  }
  
  setInterval(updateOddsTimer, 1000);
  setInterval(updateNextEventTimer, 1000);
}

function updateOddsTimer() {
  const timerElement = document.getElementById('odds-update-timer');
  if (!timerElement) return;
  
  timerElement.textContent = `${oddsUpdateCountdown}s`;
  oddsUpdateCountdown--;
  
  if (oddsUpdateCountdown < 0) {
    oddsUpdateCountdown = 4;
  }
}

function updateNextEventTimer() {
  const timerElement = document.getElementById('next-event-timer');
  if (!timerElement || !nextEventTime) {
    if (timerElement) timerElement.textContent = '--:--';
    return;
  }
  
  const now = new Date();
  const diff = nextEventTime - now;
  
  if (diff <= 0) {
    timerElement.textContent = 'Starting...';
    return;
  }
  
  const hours = Math.floor(diff / (1000 * 60 * 60));
  const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60));
  const seconds = Math.floor((diff % (1000 * 60)) / 1000);
  
  if (hours > 0) {
    timerElement.textContent = `${hours}h ${minutes}m`;
  } else if (minutes > 0) {
    timerElement.textContent = `${minutes}m ${seconds}s`;
  } else {
    timerElement.textContent = `${seconds}s`;
  }
}

window.initializeTimers = initializeTimers;

window.openBetModal = function(oddId, oddName, oddValue, eventName) {
  currentOddId = oddId;
  currentOddValue = oddValue;
  currentOddName = oddName;
  currentEventName = eventName;
  
  const modal = document.getElementById('bet-modal');
  const content = document.getElementById('bet-modal-content');
  
  content.innerHTML = `
    <div class="space-y-4">
      <div class="bg-slate-900/50 rounded-lg p-4">
        <p class="text-sm text-slate-400 mb-1">${eventName}</p>
        <p class="text-lg font-bold text-white">${oddName}</p>
        <p class="text-sm text-green-400">Odds: ${oddValue.toFixed(2)}</p>
      </div>
      
      <div>
        <label class="block text-sm font-medium text-slate-300 mb-2">Bet Amount ($)</label>
        <input 
          type="number" 
          id="bet-amount" 
          class="w-full bg-slate-900/50 border border-slate-600 rounded-lg px-4 py-3 text-white focus:border-green-500 focus:outline-none"
          placeholder="Enter amount"
          min="1"
          step="0.01"
        >
      </div>
      
      <div class="bg-slate-900/50 rounded-lg p-4">
        <div class="flex justify-between mb-2">
          <span class="text-slate-400">Potential Win:</span>
          <span id="potential-win" class="text-xl font-bold text-green-400">$0.00</span>
        </div>
      </div>
      
      <div id="bet-error" class="hidden bg-red-500/20 border border-red-500 rounded-lg p-3 text-red-300 text-sm"></div>
      
      <button 
        onclick="placeBet()" 
        class="w-full bg-gradient-to-r from-green-500 to-emerald-600 hover:from-green-600 hover:to-emerald-700 text-white font-bold py-4 rounded-lg transition-all duration-200 transform hover:scale-105"
      >
        Place Bet
      </button>
    </div>
  `;
  
  modal.classList.remove('hidden');
  
  document.getElementById('bet-amount').addEventListener('input', function(e) {
    const amount = parseFloat(e.target.value) || 0;
    const potentialWin = amount * currentOddValue;
    document.getElementById('potential-win').textContent = `$${potentialWin.toFixed(2)}`;
  });
}

window.closeBetModal = function() {
  document.getElementById('bet-modal').classList.add('hidden');
  currentOddId = null;
}

window.placeBet = async function() {
  const amount = parseFloat(document.getElementById('bet-amount').value);
  const errorDiv = document.getElementById('bet-error');
  
  if (!amount || amount <= 0) {
    errorDiv.textContent = 'Please enter a valid amount';
    errorDiv.classList.remove('hidden');
    return;
  }
  
  try {
    const response = await fetch('/api/bets', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        user_id: 1,
        odd_id: currentOddId,
        amount: amount
      })
    });
    
    const data = await response.json();
    
    if (response.ok) {
      const balance = parseFloat(document.getElementById('user-balance').textContent);
      document.getElementById('user-balance').textContent = (balance - amount).toFixed(2);
      
      closeBetModal();
      
      const notification = document.createElement('div');
      notification.className = 'fixed top-20 left-4 right-4 md:left-auto md:right-4 md:max-w-md bg-green-500 text-white px-4 md:px-6 py-3 md:py-4 rounded-lg shadow-xl z-50 transform transition-all duration-300 text-sm md:text-base';
      notification.textContent = `Bet placed successfully! $${amount.toFixed(2)} on ${currentOddName}`;
      document.body.appendChild(notification);
      
      setTimeout(() => {
        notification.style.opacity = '0';
        setTimeout(() => notification.remove(), 300);
      }, 3000);
    } else {
      errorDiv.textContent = data.errors ? data.errors.join(', ') : 'Failed to place bet';
      errorDiv.classList.remove('hidden');
    }
  } catch (error) {
    errorDiv.textContent = 'Network error. Please try again.';
    errorDiv.classList.remove('hidden');
  }
}

document.addEventListener('turbo:before-stream-render', (event) => {
  const targetElement = document.getElementById(event.target.target);
  if (targetElement && targetElement.classList.contains('odds-button')) {
    targetElement.classList.add('odds-update');
    setTimeout(() => targetElement.classList.remove('odds-update'), 500);
  }
});
