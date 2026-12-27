*** Settings ***
Library         SeleniumLibrary
Library         Collections
Library         OperatingSystem


#Keywords
Resource        ./Pages/LoginPage/LoginKeywords.resource
Resource        ./Pages/HomePage/HomePageKeywords.resource
Resource        ./Pages/ComponentsPage/ComponentsKeywords.resource
Resource        ./Pages/CheckoutPage/CheckoutKeywords.resource

#locators
Resource        ./Pages/LoginPage/LoginLocators.resource
Resource        ./Pages/HomePage/HomePageLocators.resource
Resource        ./Pages/ComponentsPage/ComponentsLocators.resource
Resource        ./Pages/CheckoutPage/CheckoutLocators.resource

*** Variables ***
${URL}         https://www.saucedemo.com/
${BROWSER}     Edge
${HEADLESS}    ${True}
${DataFolder}  Data
${LOGIN_TEST_DATA}         ${None}
${HOMEPAGE_TEST_DATA}      ${None}
${COMPONENTS_TEST_DATA}    ${None}
${CHECKOUT_TEST_DATA}      ${None}




${CredentialsJson}             Resources/Settings/credentials.json


*** Keywords ***
Go to Login Page
    IF    ${HEADLESS}
        ${options}=    Evaluate    getattr(selenium.webdriver, '${BROWSER}Options')()    modules=selenium.webdriver
        FOR    ${argument}    IN    --headless=new    --disable-gpu    --no-sandbox    --disable-dev-shm-usage    --window-size=1920,1080
            Call Method    ${options}    add_argument    ${argument}
        END
        Create Webdriver    ${BROWSER}    options=${options}
        Go To    ${URL}
    ELSE
        Open Browser    ${URL}    ${BROWSER}
    END

    
Close the login page
    Run Keyword And Ignore Error    Run Keyword If Test Failed    Capture Page Screenshot
    Close Browser

Click when ready
    [Documentation]    Clica assim que o elemento estiver pronto. Repete se a página o redesenhar entretanto.
    [Arguments]    ${locator}
    Wait Until Keyword Succeeds    10s    500ms    Click Element    ${locator}

Open menu until visible
    [Documentation]    Clica no botão do menu e confirma que abriu. Repete se o clique for ignorado durante a animação.
    [Arguments]    ${button}    ${expected_element}
    Wait Until Keyword Succeeds    15s    500ms    Click and expect visible    ${button}    ${expected_element}

Click and expect visible
    [Arguments]    ${button}    ${expected_element}
    ${already_open}=    Run Keyword And Return Status    Element Should Be Visible    ${expected_element}
    IF    not ${already_open}    Click Element    ${button}
    Wait Until Element Is Visible    ${expected_element}    3s

Load test data file
    [Arguments]    ${file_name}
    ${file_path}=    Set Variable    ${DataFolder}/${file_name}
    ${json_text}=    Get File    ${file_path}
    ${json_data}=    Evaluate    json.loads(r'''${json_text}''')    modules=json
    RETURN    ${json_data}

