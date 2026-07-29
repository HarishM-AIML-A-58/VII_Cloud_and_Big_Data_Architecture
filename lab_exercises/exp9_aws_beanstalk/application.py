from flask import Flask

application = Flask(__name__)

@application.route('/')
def home():
    return """
    <html>
        <head><title>AWS Elastic Beanstalk App</title></head>
        <body style="font-family: Arial; padding: 50px; background-color: #232f3e; color: white;">
            <h1>Deployed via AWS Elastic Beanstalk (PaaS)</h1>
            <p>Application Version: 1.0.0</p>
            <p>Environment: Production-Beanstalk-Env</p>
            <p>Status: Healthy & Auto-Scaled</p>
        </body>
    </html>
    """

if __name__ == '__main__':
    application.run(host='0.0.0.0', port=5000)
