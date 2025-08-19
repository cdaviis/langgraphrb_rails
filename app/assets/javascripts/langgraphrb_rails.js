// LangGraphRB Rails JavaScript
// This file provides enhanced functionality for LangGraphRB Rails integration

document.addEventListener('DOMContentLoaded', function() {
  // Initialize all LangGraphRB chat interfaces
  initLangGraphChats();
});

// Initialize all chat interfaces
function initLangGraphChats() {
  const chatForms = document.querySelectorAll('.langgraph-chat-form');
  
  chatForms.forEach(function(form) {
    initChatForm(form);
  });
}

// Initialize a single chat form
function initChatForm(form) {
  const container = form.closest('.langgraph-chat-container');
  const messagesContainer = container.querySelector('.langgraph-messages');
  
  form.addEventListener('submit', function(event) {
    // Check if this is a streaming form with an EventSource
    if (form.dataset.streaming !== 'true') {
      // Handle regular AJAX form submission
      handleRegularFormSubmit(event, form, messagesContainer);
    }
  });
  
  // Auto-resize textarea
  const textarea = form.querySelector('textarea');
  if (textarea) {
    textarea.addEventListener('input', function() {
      this.style.height = 'auto';
      this.style.height = (this.scrollHeight) + 'px';
    });
  }
  
  // Scroll to bottom initially
  if (messagesContainer) {
    messagesContainer.scrollTop = messagesContainer.scrollHeight;
  }
}

// Handle regular form submission via AJAX
function handleRegularFormSubmit(event, form, messagesContainer) {
  event.preventDefault();
  
  const messageInput = form.querySelector('textarea, input[name="message"]');
  const userMessage = messageInput.value.trim();
  
  if (!userMessage) return;
  
  // Add user message to the UI
  addMessageToUI(messagesContainer, userMessage, 'user');
  
  // Clear the input
  messageInput.value = '';
  messageInput.style.height = 'auto';
  
  // Prepare form data
  const formData = new FormData(form);
  
  // Show typing indicator if it exists
  const typingIndicator = form.closest('.langgraph-chat-container').querySelector('.langgraph-typing-indicator');
  if (typingIndicator) {
    typingIndicator.style.display = 'block';
  }
  
  // Send the AJAX request
  fetch(form.action, {
    method: form.method || 'POST',
    body: formData,
    headers: {
      'Accept': 'application/json'
    }
  })
  .then(response => response.json())
  .then(data => {
    // Hide typing indicator
    if (typingIndicator) {
      typingIndicator.style.display = 'none';
    }
    
    // Add assistant response to the UI
    if (data.response) {
      addMessageToUI(messagesContainer, data.response, 'assistant');
    }
  })
  .catch(error => {
    console.error('Error:', error);
    // Hide typing indicator
    if (typingIndicator) {
      typingIndicator.style.display = 'none';
    }
    
    // Add error message
    addMessageToUI(messagesContainer, 'Sorry, an error occurred. Please try again.', 'system');
  });
}

// Add a message to the UI
function addMessageToUI(container, message, role) {
  const messageDiv = document.createElement('div');
  messageDiv.className = `langgraph-message ${role}`;
  
  const messageP = document.createElement('p');
  messageP.textContent = message;
  
  messageDiv.appendChild(messageP);
  container.appendChild(messageDiv);
  
  // Scroll to bottom
  container.scrollTop = container.scrollHeight;
}

// Setup streaming connection
function setupEventSource(url, messagesContainer, typingIndicator) {
  const eventSource = new EventSource(url);
  
  // Create a div for the assistant's response
  const assistantDiv = document.createElement('div');
  assistantDiv.className = 'langgraph-message assistant';
  const assistantP = document.createElement('p');
  assistantDiv.appendChild(assistantP);
  messagesContainer.appendChild(assistantDiv);
  
  // Handle incoming messages
  eventSource.onmessage = function(event) {
    const data = JSON.parse(event.data);
    
    // Hide typing indicator when complete
    if (data.completed) {
      typingIndicator.style.display = 'none';
      eventSource.close();
    }
    
    // Update the assistant's message if there's a response
    if (data.state && data.state.response) {
      assistantP.textContent = data.state.response;
      messagesContainer.scrollTop = messagesContainer.scrollHeight;
    }
  };
  
  // Handle errors
  eventSource.onerror = function() {
    typingIndicator.style.display = 'none';
    eventSource.close();
  };
  
  return eventSource;
}
