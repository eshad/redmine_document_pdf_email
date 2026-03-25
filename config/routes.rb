# frozen_string_literal: true

Rails.application.routes.draw do
  get 'documents/:id/pdf', to: 'document_pdf_email#pdf', as: 'document_pdf'
  get 'documents/:id/email', to: 'document_pdf_email#send_email', as: 'document_email'
  post 'documents/:id/email', to: 'document_pdf_email#send_email'
end
