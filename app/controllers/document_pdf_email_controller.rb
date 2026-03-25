# frozen_string_literal: true

class DocumentPdfEmailController < ApplicationController
  include RedmineDocumentPdfEmail::DocumentPdfHelper

  before_action :find_document
  before_action :authorize_view
  before_action :load_users, only: [:send_email]

  helper :attachments
  helper :custom_fields

  # GET /documents/:id/pdf
  def pdf
    filename = "#{@document.title.parameterize}-#{@document.id}.pdf"

    send_data(
      document_to_pdf(@document, @project),
      type: 'application/pdf',
      filename: filename,
      disposition: 'inline'
    )
  end

  # GET /documents/:id/email - Show email form
  # POST /documents/:id/email - Send email
  def send_email
    if request.post?
      to = params[:to]
      subject = params[:subject].presence || "Document: #{@document.title}"
      body = params[:body]
      include_pdf = params[:include_pdf] == '1'

      if to.blank?
        flash[:error] = l(:error_empty_recipients)
        redirect_to document_path(@document)
        return
      end

      begin
        send_document_email(to, subject, body, include_pdf)
        flash[:notice] = l(:notice_email_sent)
      rescue => e
        Rails.logger.error("Document email failed: #{e.message}")
        flash[:error] = l(:error_email_failed, message: e.message)
      end

      redirect_to document_path(@document)
    end
  end

  private

  def find_document
    @document = Document.find(params[:id])
    @project = @document.project
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def authorize_view
    unless User.current.allowed_to?(:view_documents, @project)
      deny_access
    end
  end

  def load_users
    @users = User.active.to_a.select { |u| u.mail.present? }
  end

  def send_document_email(to, subject, body, include_pdf)
    pdf_data = include_pdf ? document_to_pdf(@document, @project) : nil
    pdf_filename = include_pdf ? "#{@document.title.parameterize}-#{@document.id}.pdf" : nil

    # Send via localhost:2525/send_email endpoint
    uri = URI.parse('http://localhost:2525/send_email')
    http = Net::HTTP.new(uri.host, uri.port)
    http.open_timeout = 10
    http.read_timeout = 30

    request = Net::HTTP::Post.new(uri.path)
    request['Content-Type'] = 'application/json'

    payload = {
      to: to.split(',').map(&:strip),
      subject: subject,
      body: body,
      from: "Redmine <#{Setting.mail_from.presence || 'redmine@example.com'}>"
    }

    if include_pdf && pdf_data
      payload[:attachments] = [{
        filename: pdf_filename,
        content: Base64.strict_encode64(pdf_data),
        content_type: 'application/pdf'
      }]
    end

    request.body = payload.to_json

    response = http.request(request)

    unless response.is_a?(Net::HTTPSuccess)
      raise "Email server returned #{response.code}: #{response.body}"
    end
  end
end
