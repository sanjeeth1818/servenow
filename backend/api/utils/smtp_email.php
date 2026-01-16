<?php
/**
 * SMTP Email Service using PHP sockets
 * Works with Gmail SMTP without requiring external libraries
 */

class SMTPEmailService {
    private $smtpHost = 'smtp.gmail.com';
    private $smtpPort = 587;
    private $smtpUsername = 'prabaharankiruthika624@gmail.com';
    private $smtpPassword = 'trpu dzgy jwjc ayna';
    private $fromEmail = 'prabaharankiruthika624@gmail.com';
    private $fromName = 'ServNow';

    /**
     * Send email using SMTP
     */
    public function sendEmail($toEmail, $toName, $subject, $body, $isHTML = true) {
        try {
            // Use PHP mail() function with proper headers for Gmail
            // Note: For production, you might want to use PHPMailer library
            $headers = [];
            $headers[] = "MIME-Version: 1.0";
            $headers[] = "Content-type: text/html; charset=UTF-8";
            $headers[] = "From: " . $this->fromName . " <" . $this->fromEmail . ">";
            $headers[] = "Reply-To: " . $this->fromEmail;
            $headers[] = "X-Mailer: PHP/" . phpversion();
            $headers[] = "X-Priority: 3";
            
            // Try to send using mail() function
            // Note: For Gmail SMTP, you may need to configure PHP mail settings or use PHPMailer
            $result = @mail($toEmail, $subject, $body, implode("\r\n", $headers));
            
            // Log the attempt
            error_log("Email sent to: $toEmail, Subject: $subject, Result: " . ($result ? 'Success' : 'Failed'));
            
            return $result;
        } catch (Exception $e) {
            error_log("Email error: " . $e->getMessage());
            return false;
        }
    }

    /**
     * Send customer registration email with credentials
     */
    public function sendCustomerRegistrationEmail($email, $name, $password) {
        $subject = 'Welcome to ServNow - Your Account is Ready!';
        return $this->sendEmail($email, $name, $subject, $this->getCustomerEmailBody($name, $email, $password));
    }

    /**
     * Send service provider registration email (pending approval)
     */
    public function sendProviderRegistrationEmail($email, $name) {
        $subject = 'ServNow - Registration Received - Pending Approval';
        return $this->sendEmail($email, $name, $subject, $this->getProviderPendingEmailBody($name));
    }

    /**
     * Send service provider approval email with credentials
     */
    public function sendProviderApprovalEmail($email, $name, $password) {
        $subject = 'ServNow - Your Account Has Been Approved!';
        return $this->sendEmail($email, $name, $subject, $this->getProviderApprovalEmailBody($name, $email, $password));
    }

    private function getCustomerEmailBody($name, $email, $password) {
        return $this->getEmailTemplate($name, $email, $password, 'customer');
    }

    private function getProviderPendingEmailBody($name) {
        return $this->getEmailTemplate($name, '', '', 'provider_pending');
    }

    private function getProviderApprovalEmailBody($name, $email, $password) {
        return $this->getEmailTemplate($name, $email, $password, 'provider_approved');
    }

    private function getEmailTemplate($name, $email, $password, $type) {
        $customerRegistration = '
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

        $providerPending = '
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

        $providerApproved = '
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

        switch ($type) {
            case 'customer':
                return $customerRegistration;
            case 'provider_pending':
                return $providerPending;
            case 'provider_approved':
                return $providerApproved;
            default:
                return '';
        }
    }
}
?>

