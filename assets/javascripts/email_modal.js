// Email Modal JavaScript
(function() {
  'use strict';

  window.EmailModal = {
    init: function() {
      this.bindEvents();
    },

    bindEvents: function() {
      // Close modal when clicking overlay
      document.addEventListener('click', function(e) {
        if (e.target.classList.contains('email-modal-overlay')) {
          EmailModal.close();
        }
      });

      // Close modal with Escape key
      document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape') {
          EmailModal.close();
        }
      });
    },

    open: function(modalId) {
      var modal = document.getElementById(modalId);
      if (modal) {
        modal.style.display = 'flex';
        document.body.style.overflow = 'hidden';
        // Focus first input
        var firstInput = modal.querySelector('input[type="text"], select');
        if (firstInput) firstInput.focus();
      }
    },

    close: function() {
      var modals = document.querySelectorAll('.email-modal-overlay');
      modals.forEach(function(modal) {
        modal.style.display = 'none';
      });
      document.body.style.overflow = '';
    },

    addRecipient: function(selectId, inputId) {
      var select = document.getElementById(selectId);
      var input = document.getElementById(inputId);
      if (select && input) {
        var email = select.value.trim();
        if (email) {
          var currentEmails = input.value.split(',').map(function(e) {
            return e.trim();
          }).filter(function(e) {
            return e;
          });
          if (currentEmails.indexOf(email) === -1) {
            currentEmails.push(email);
            input.value = currentEmails.join(', ');
          }
          select.selectedIndex = 0;
        }
      }
    },

    submitForm: function(formId, previewId, bodyFieldId) {
      var form = document.getElementById(formId);
      var preview = document.getElementById(previewId);
      var bodyField = document.getElementById(bodyFieldId);
      var toInput = form.querySelector('input[name="to"]');

      if (toInput && !toInput.value.trim()) {
        alert('Please specify at least one recipient.');
        toInput.focus();
        return false;
      }

      if (preview && bodyField) {
        bodyField.value = preview.innerHTML;
      }

      return true;
    }
  };

  // Auto-init when DOM is ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function() {
      EmailModal.init();
    });
  } else {
    EmailModal.init();
  }
})();
