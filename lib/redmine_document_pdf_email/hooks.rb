# frozen_string_literal: true

module RedmineDocumentPdfEmail
  class Hooks < Redmine::Hook::ViewListener
    render_on :view_documents_show_contextual, partial: 'document_pdf_email/action_buttons'
  end
end
