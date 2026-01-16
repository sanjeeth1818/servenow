<?php
/**
 * Email Service
 * Handles sending emails using PHPMailer (Gmail SMTP)
 */

require_once __DIR__ . '/../../vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\SMTP;
use PHPMailer\PHPMailer\Exception;

class EmailService {
    private $mail;
    
    // Gmail credentials
    private $smtpHost = 'smtp.gmail.com';
    private $smtpPort = 587;
    private $smtpUsername = 'prabaharankiruthika624@gmail.com';
    private $smtpPassword = 'trpu dzgy jwjc ayna';
    private $fromEmail = 'prabaharankiruthika624@gmail.com';
    private $fromName = 'ServNow';

    public function __construct() {
        $this->mail = new PHPMailer(true);
        
        try {
            // Server settings
            $this->mail->isSMTP();
            $this->mail->Host = $this->smtpHost;
            $this->mail->SMTPAuth = true;
            $this->mail->Username = $this->smtpUsername;
            $this->mail->Password = $this->smtpPassword;
            $this->mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
            $this->mail->Port = $this->smtpPort;
            $this->mail->CharSet = 'UTF-8';
            
            // Sender
            $this->mail->setFrom($this->fromEmail, $this->fromName);
            
            // Disable debug output in production
            $this->mail->SMTPDebug = 0;
        } catch (Exception $e) {
            error_log("EmailService Error: " . $e->getMessage());
        }
    }

    /**
     * Send email using PHPMailer (Gmail SMTP)
     */
    public function sendEmail($toEmail, $toName, $subject, $body, $isHTML = true) {
        try {
            $this->mail->clearAddresses();
            $this->mail->clearAttachments();
            
            // Recipient
            $this->mail->addAddress($toEmail, $toName);
            
            // Content
            $this->mail->isHTML($isHTML);
            $this->mail->Subject = $subject;
            $this->mail->Body = $body;
            
            // Send email
            $this->mail->send();
            error_log("Email sent successfully to: $toEmail");
            return true;
        } catch (Exception $e) {
            error_log("Email sending failed: " . $this->mail->ErrorInfo);
            return false;
        }
    }

    /**
     * Send customer registration email with credentials
     */
    public function sendCustomerRegistrationEmail($email, $name, $password) {
        $subject = 'Welcome to ServNow - Your Account is Ready!';
        
        $body = '
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
                .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
                .credentials { background: white; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #667eea; }
                .credential-item { margin: 10px 0; }
                .credential-label { font-weight: bold; color: #555; }
                .credential-value { color: #333; font-size: 16px; background: #f5f5f5; padding: 10px; border-radius: 4px; }
                .button { display: inline-block; padding: 12px 30px; background: #667eea; color: white; text-decoration: none; border-radius: 5px; margin: 20px 0; }
                .footer { text-align: center; margin-top: 30px; color: #777; font-size: 12px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>Welcome to ServNow!</h1>
                    <p>Instant Help. Anytime. Anywhere.</p>
                </div>
                <div class="content">
                    <h2>Hello ' . htmlspecialchars($name) . ',</h2>
                    <p>Thank you for registering with ServNow! We are excited to have you as part of our community.</p>
                    <p>Your account has been successfully created. You can now log in and start requesting services from verified service providers in your area.</p>
                    
                    <div class="credentials">
                        <h3 style="margin-top: 0; color: #667eea;">Your Login Credentials</h3>
                        <div class="credential-item">
                            <span class="credential-label">Email:</span>
                            <div class="credential-value">' . htmlspecialchars($email) . '</div>
                        </div>
                        <div class="credential-item">
                            <span class="credential-label">Password:</span>
                            <div class="credential-value">' . htmlspecialchars($password) . '</div>
                        </div>
                    </div>
                    
                    <p><strong>⚠️ Please save these credentials in a secure place for future reference.</strong></p>
                    
                    <p>You can now:</p>
                    <ul>
                        <li>Search for service providers in your area</li>
                        <li>Request services instantly</li>
                        <li>Track your service requests</li>
                        <li>Rate and review completed services</li>
                    </ul>
                    
                    <p>If you have any questions or need assistance, please don\'t hesitate to contact our support team.</p>
                    
                    <p>Best regards,<br><strong>The ServNow Team</strong></p>
                </div>
                <div class="footer">
                    <p>This is an automated email. Please do not reply to this message.</p>
                    <p>&copy; ' . date('Y') . ' ServNow. All rights reserved.</p>
                </div>
            </div>
        </body>
        </html>
        ';
        
        return $this->sendEmail($email, $name, $subject, $body);
    }

    /**
     * Send service provider registration email (pending approval)
     */
    public function sendProviderRegistrationEmail($email, $name) {
        $subject = 'ServNow - Registration Received - Pending Approval';
        
        $body = '
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(135deg, #ff9800 0%, #f57c00 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
                .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
                .notice { background: #fff3e0; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #ff9800; }
                .footer { text-align: center; margin-top: 30px; color: #777; font-size: 12px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>Welcome to ServNow!</h1>
                    <p>Service Provider Registration</p>
                </div>
                <div class="content">
                    <h2>Hello ' . htmlspecialchars($name) . ',</h2>
                    <p>Thank you for registering as a Service Provider with ServNow!</p>
                    <p>We have received your registration and your application is currently under review by our administration team.</p>
                    
                    <div class="notice">
                        <h3 style="margin-top: 0; color: #ff9800;">⏳ Pending Admin Approval</h3>
                        <p>Your account is waiting for admin approval. Our team will review your application and verify your credentials.</p>
                        <p><strong>You will receive another email once your account has been approved with your login credentials.</strong></p>
                    </div>
                    
                    <p>During the review process, our team will:</p>
                    <ul>
                        <li>Verify your service provider information</li>
                        <li>Review your experience and qualifications</li>
                        <li>Confirm your service category</li>
                    </ul>
                    
                    <p>Once approved, you will be able to:</p>
                    <ul>
                        <li>Receive service requests from customers</li>
                        <li>Accept or decline service requests</li>
                        <li>Manage your availability</li>
                        <li>Track your completed jobs and earnings</li>
                    </ul>
                    
                    <p>We will notify you via email as soon as your account is approved. This usually takes 24-48 hours.</p>
                    
                    <p>If you have any questions, please contact our support team.</p>
                    
                    <p>Best regards,<br><strong>The ServNow Team</strong></p>
                </div>
                <div class="footer">
                    <p>This is an automated email. Please do not reply to this message.</p>
                    <p>&copy; ' . date('Y') . ' ServNow. All rights reserved.</p>
                </div>
            </div>
        </body>
        </html>
        ';
        
        return $this->sendEmail($email, $name, $subject, $body);
    }

    /**
     * Send service provider approval email with credentials
     */
    public function sendProviderApprovalEmail($email, $name, $password) {
        $subject = 'ServNow - Your Account Has Been Approved!';
        
        $body = '
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(135deg, #4caf50 0%, #2e7d32 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
                .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
                .success { background: #e8f5e9; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #4caf50; text-align: center; }
                .credentials { background: white; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #4caf50; }
                .credential-item { margin: 10px 0; }
                .credential-label { font-weight: bold; color: #555; }
                .credential-value { color: #333; font-size: 16px; background: #f5f5f5; padding: 10px; border-radius: 4px; }
                .button { display: inline-block; padding: 12px 30px; background: #4caf50; color: white; text-decoration: none; border-radius: 5px; margin: 20px 0; }
                .footer { text-align: center; margin-top: 30px; color: #777; font-size: 12px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>🎉 Congratulations!</h1>
                    <p>Your Account Has Been Approved</p>
                </div>
                <div class="content">
                    <h2>Hello ' . htmlspecialchars($name) . ',</h2>
                    
                    <div class="success">
                        <h3 style="margin-top: 0; color: #4caf50; font-size: 24px;">✅ Account Approved!</h3>
                        <p style="font-size: 16px;">Great news! Your service provider account has been approved by our admin team.</p>
                    </div>
                    
                    <p>You can now log in to your account and start receiving service requests from customers in your area!</p>
                    
                    <div class="credentials">
                        <h3 style="margin-top: 0; color: #4caf50;">Your Login Credentials</h3>
                        <div class="credential-item">
                            <span class="credential-label">Email:</span>
                            <div class="credential-value">' . htmlspecialchars($email) . '</div>
                        </div>
                        <div class="credential-item">
                            <span class="credential-label">Password:</span>
                            <div class="credential-value">' . htmlspecialchars($password) . '</div>
                        </div>
                    </div>
                    
                    <p><strong>⚠️ Please save these credentials in a secure place for future reference.</strong></p>
                    ' . ($password === "Please use the password you created during registration" ? '<p style="background: #fff3e0; padding: 10px; border-radius: 4px; border-left: 3px solid #ff9800;"><em>Note: Please use the password you set when you registered your account.</em></p>' : '') . '
                    
                    <p>As an approved service provider, you can now:</p>
                    <ul>
                        <li>✅ Log in to your account</li>
                        <li>✅ Receive service requests from customers</li>
                        <li>✅ Accept or decline service requests</li>
                        <li>✅ Manage your profile and availability</li>
                        <li>✅ Track your completed jobs and ratings</li>
                        <li>✅ Earn money by providing quality services</li>
                    </ul>
                    
                    <p><strong>Welcome to the ServNow family!</strong> We\'re excited to have you as part of our service provider network.</p>
                    
                    <p>If you have any questions or need assistance, please don\'t hesitate to contact our support team.</p>
                    
                    <p>Best regards,<br><strong>The ServNow Team</strong></p>
                </div>
                <div class="footer">
                    <p>This is an automated email. Please do not reply to this message.</p>
                    <p>&copy; ' . date('Y') . ' ServNow. All rights reserved.</p>
                </div>
            </div>
        </body>
        </html>
        ';
        
        return $this->sendEmail($email, $name, $subject, $body);
    }

    /**
     * Send service provider rejection email
     */
    public function sendProviderRejectionEmail($email, $name, $rejectionReason = '') {
        $subject = 'ServNow - Application Status Update';
        
        $body = '
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
                .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                .header { background: linear-gradient(135deg, #f44336 0%, #c62828 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
                .content { background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }
                .notice { background: #ffebee; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #f44336; }
                .reason-box { background: white; padding: 15px; border-radius: 8px; margin: 15px 0; border: 1px solid #e0e0e0; }
                .footer { text-align: center; margin-top: 30px; color: #777; font-size: 12px; }
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>Application Status Update</h1>
                    <p>ServNow Service Provider</p>
                </div>
                <div class="content">
                    <h2>Hello ' . htmlspecialchars($name) . ',</h2>
                    <p>Thank you for your interest in becoming a service provider with ServNow.</p>
                    
                    <div class="notice">
                        <h3 style="margin-top: 0; color: #f44336;">Application Not Approved</h3>
                        <p>After careful review of your application, we regret to inform you that your service provider account has not been approved at this time.</p>
                    </div>
                    
                    ' . (!empty($rejectionReason) ? '
                    <div class="reason-box">
                        <h4 style="margin-top: 0; color: #555;">Reason:</h4>
                        <p style="color: #333;">' . nl2br(htmlspecialchars($rejectionReason)) . '</p>
                    </div>
                    ' : '') . '
                    
                    <p><strong>What happens next?</strong></p>
                    <ul>
                        <li>Your account has been deactivated</li>
                        <li>You will not be able to log in or receive service requests</li>
                        <li>If you believe this is an error, please contact our support team</li>
                    </ul>
                    
                    <p>If you would like to reapply in the future, please ensure:</p>
                    <ul>
                        <li>All information provided is accurate and complete</li>
                        <li>Required documentation is submitted</li>
                        <li>Your service category matches your qualifications</li>
                    </ul>
                    
                    <p>If you have any questions about this decision or would like to discuss your application further, please don\'t hesitate to contact our support team.</p>
                    
                    <p>Best regards,<br><strong>The ServNow Team</strong></p>
                </div>
                <div class="footer">
                    <p>This is an automated email. Please do not reply to this message.</p>
                    <p>&copy; ' . date('Y') . ' ServNow. All rights reserved.</p>
                </div>
            </div>
        </body>
        </html>
        ';
        
        return $this->sendEmail($email, $name, $subject, $body);
    }
}
?>
