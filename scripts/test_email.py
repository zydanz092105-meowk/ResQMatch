import os
import smtplib
from email.message import EmailMessage
from dotenv import load_dotenv

# Load variables from the .env file
load_dotenv()

EMAIL_ADDRESS = os.getenv("SMTP_EMAIL")

EMAIL_PASSWORD = os.getenv("SMTP_PASSWORD")

# Build the email
msg = EmailMessage()
msg['Subject'] = "ResQMatch - Checkpoint 1 Test"
msg['From'] = EMAIL_ADDRESS
msg['To'] = EMAIL_ADDRESS  # Sending to yourself to verify it works
msg.set_content("If you are reading this, your email configuration is working perfectly for the ResQMatch system!")

try:
    print("Connecting to Gmail...")
    # Connect to Gmail's secure SMTP server
    with smtplib.SMTP_SSL('smtp.gmail.com', 465) as smtp:
        smtp.login(EMAIL_ADDRESS, EMAIL_PASSWORD)
        smtp.send_message(msg)
    print("Success! Check your inbox.")
except Exception as e:
    print(f"Failed to send email. Error: {e}")