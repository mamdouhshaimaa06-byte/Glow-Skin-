"""Sends the verification / reset codes by email.

If SMTP_HOST is not set in .env, the email is just printed in the terminal
(handy while developing: you copy the code from the terminal)."""

import os
import smtplib
from email.message import EmailMessage


def send_email(to: str, subject: str, body: str):
    host = os.getenv("SMTP_HOST")

    if not host:
        print(f"\n===== [DEV EMAIL] to: {to} =====\n{subject}\n{body}\n=============================\n")
        return

    msg = EmailMessage()
    msg["From"] = os.getenv("SMTP_FROM") or os.getenv("SMTP_USER")
    msg["To"] = to
    msg["Subject"] = subject
    msg.set_content(body)

    with smtplib.SMTP(host, int(os.getenv("SMTP_PORT", "587")), timeout=15) as server:
        server.starttls()
        server.login(os.getenv("SMTP_USER"), os.getenv("SMTP_PASSWORD"))
        server.send_message(msg)


def send_code(to: str, code: str, purpose: str):
    if purpose == "verify_email":
        send_email(
            to,
            "Verify your Glowy Skin account",
            f"Your verification code is: {code}\n\nIt expires in 10 minutes.",
        )
    else:
        send_email(
            to,
            "Reset your Glowy Skin password",
            f"Your password reset code is: {code}\n\nIt expires in 10 minutes.\n"
            "If you didn't ask for this, you can ignore this email.",
        )
