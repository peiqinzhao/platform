Feature: Testing the v5 Password Reset API

    Scenario: Generating a password reset
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "email":"demo@ushahidi.com"
            }
            """
        When I request "/passwordreset"
        Then the response is JSON
        And the "result.mail-to-reset-password" property is true
        Then the guzzle status code should be 200

    Scenario: Generating a password reset for an unknown email gives the same response
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "email":"nobody@ushahidi.com"
            }
            """
        When I request "/passwordreset"
        Then the response is JSON
        And the "result.mail-to-reset-password" property is true
        Then the guzzle status code should be 200

    Scenario: Generating a password reset without an email fails
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {}
            """
        When I request "/passwordreset"
        Then the response is JSON
        And the "errors.failed_validations" property count is "1"
        And the "errors.failed_validations.0.field" property equals "email"
        Then the guzzle status code should be 422

    Scenario: Generating a password reset with an invalid email fails
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "email":"not-an-email"
            }
            """
        When I request "/passwordreset"
        Then the response is JSON
        And the "errors.failed_validations" property count is "1"
        And the "errors.failed_validations.0.field" property equals "email"
        Then the guzzle status code should be 422

    @resetFixture
    Scenario: Reset a users password
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "token":"testresettoken",
                "password":"abcd1234"
            }
            """
        When I request "/passwordreset/confirm"
        Then the response is JSON
        And the "result.confirm-reset-password" property is true
        Then the guzzle status code should be 200
        Given that I want to make a new "access_token"
        And that the request "Content-Type" header is "application/x-www-form-urlencoded"
        And that the request "data" is:
            """
              grant_type=password&client_id=demoapp&client_secret=demopass&username=demo@ushahidi.com&password=abcd1234
            """
        And that the api_url is ""
        When I request "oauth/token"
        Then the response is JSON
        And the response has a "access_token" property
        Then the guzzle status code should be 200

    @resetFixture
    Scenario: A password reset token cannot be used twice
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "token":"testresettoken2",
                "password":"abcd1234"
            }
            """
        When I request "/passwordreset/confirm"
        Then the guzzle status code should be 200
        Given that I want to make a new "user"
        And that the request "data" is:
            """
            {
                "token":"testresettoken2",
                "password":"efgh5678"
            }
            """
        When I request "/passwordreset/confirm"
        Then the response is JSON
        And the "errors.failed_validations" property count is "1"
        And the "errors.failed_validations.0.field" property equals "token"
        Then the guzzle status code should be 422

    Scenario: Fail to reset a users password with an invalid token
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "token":"notavalidtoken",
                "password":"abcd1234"
            }
            """
        When I request "/passwordreset/confirm"
        Then the response is JSON
        And the "errors.failed_validations" property count is "1"
        And the "errors.failed_validations.0.field" property equals "token"
        Then the guzzle status code should be 422

    Scenario: Fail to reset a users password with an expired token
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "token":"testexpiredresettoken",
                "password":"abcd1234"
            }
            """
        When I request "/passwordreset/confirm"
        Then the response is JSON
        And the "errors.failed_validations" property count is "1"
        And the "errors.failed_validations.0.field" property equals "token"
        Then the guzzle status code should be 422

    Scenario: Fail to reset a users password
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "token":"testresettoken2",
                "password":"a"
            }
            """
        When I request "/passwordreset/confirm"
        Then the response is JSON
        And the "errors.failed_validations" property count is "1"
        And the "errors.failed_validations.0.field" property equals "password"
        Then the guzzle status code should be 422

    Scenario: Fail to reset a users password without a token and a password
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {}
            """
        When I request "/passwordreset/confirm"
        Then the response is JSON
        And the "errors.failed_validations" property count is "2"
        And the "errors.failed_validations.0.field" property equals "token"
        And the "errors.failed_validations.1.field" property equals "password"
        Then the guzzle status code should be 422
