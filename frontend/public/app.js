const button = document.querySelector('#refresh');
async function refresh() {
  button.disabled = true;
  try {
    const response = await fetch('/api/message');
    if (!response.ok) throw new Error('Connection failed');
    const data = await response.json();
    document.querySelector('#message').textContent = data.message;
    document.querySelector('#mode').textContent = `Connected · ${data.deployment}`;
  } catch {
    document.querySelector('#message').textContent = 'Backend unavailable';
    document.querySelector('#mode').textContent = 'Check that the Flask service is running, then retry.';
  } finally {
    button.disabled = false;
  }
}
button.addEventListener('click', refresh);
refresh();
