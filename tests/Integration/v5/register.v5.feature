Feature: Testing the v5 Register API

    Scenario: Registering a User
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "realname":"New User",
                "email":"newuser@ushahidi.com",
                "password":"testing",
                "role":"admin"
            }
            """
        When I request "/register"
        Then the response is JSON
        And the response has a "result.id" property
        And the type of the "result.id" property is "numeric"
        And the "result.email" property equals "newuser@ushahidi.com"
        And the "result.realname" property equals "New User"
        And the "result.role" property equals "user"
        And the response does not have a "result.password" property
        Then the guzzle status code should be 200

    Scenario: A registered user can log in with the new credentials
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "realname":"New User",
                "email":"newuser2@ushahidi.com",
                "password":"testing123"
            }
            """
        When I request "/register"
        Then the guzzle status code should be 200
        Given that I want to make a new "access_token"
        And that the request "Content-Type" header is "application/x-www-form-urlencoded"
        And that the request "data" is:
            """
              grant_type=password&client_id=demoapp&client_secret=demopass&username=newuser2@ushahidi.com&password=testing123
            """
        And that the api_url is ""
        When I request "oauth/token"
        Then the response is JSON
        And the response has a "access_token" property
        Then the guzzle status code should be 200

    Scenario: Registering with an email that is already in use fails
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "realname":"Robbie Again",
                "email":"robbie@ushahidi.com",
                "password":"testing"
            }
            """
        When I request "/register"
        Then the response is JSON
        And the "errors.failed_validations.0.field" property equals "email"
        And the "errors.failed_validations" property count is "1"
        Then the guzzle status code should be 422

    Scenario: Registering without the required fields fails
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {}
            """
        When I request "/register"
        Then the response is JSON
        And the "errors.failed_validations" property count is "3"
        And the "errors.failed_validations.0.field" property equals "email"
        And the "errors.failed_validations.1.field" property equals "password"
        And the "errors.failed_validations.2.field" property equals "realname"
        Then the guzzle status code should be 422

    Scenario: Registering with an invalid email and a short password fails
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "realname":"New User",
                "email":"not-an-email",
                "password":"abc"
            }
            """
        When I request "/register"
        Then the response is JSON
        And the "errors.failed_validations" property count is "2"
        And the "errors.failed_validations.0.field" property equals "email"
        And the "errors.failed_validations.1.field" property equals "password"
        Then the guzzle status code should be 422

    @disableRegistration
    Scenario: Registering as a user when a deployment has registration disabled
        Given that I want to make a new "user"
        And that the api_url is "api/v5"
        And that the request "data" is:
            """
            {
                "realname":"John Tae",
                "email":"john@ushahidi.com",
                "password":"testing"
            }
            """
        When I request "/register"
        Then the response is JSON
        And the "errors.0.message" property equals "Registration Disabled"
        Then the guzzle status code should be 403
