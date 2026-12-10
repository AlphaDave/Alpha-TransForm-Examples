ON *button_SpeechToFields

    ' Record the inspector's observations.

    ainfo = recordAudio("Describe the condition of the vehicle")

    IF ainfo.state != "recorded"
        return
    ENDIF

    ' Verify that audio data is available.

    IF !ainfo.base64
        msgShowBasic("No Audio", "No audio data was recorded. Please try again.")
        return
    ENDIF

    IF !ainfo.mimeType
        msgShowBasic("Audio Error", "The audio format could not be determined.")
        return
    ENDIF

    ' Construct the Gemini prompt.

    prompt = "You are a vehicle inspection assistant. "
    prompt = prompt & "Listen to the audio recording and extract the vehicle inspection information. "
    prompt = prompt & "Return only a valid JSON object with the following properties: "
    prompt = prompt & "vehicleId, mileage, fuelLevel, leftFrontTire, rightFrontTire, leftRearTire, rightRearTire, headlights, brakeLights, oilWarningLight, inspectionNotes. "
    prompt = prompt & "Property names are case sensitive. "
    prompt = prompt & "vehicleId must be a string. "
    prompt = prompt & "mileage must be a number without commas. "
    prompt = prompt & "fuelLevel must be Empty, 1/4, 1/2, 3/4, or Full. "
    prompt = prompt & "Tire and exterior light conditions must be Pass, Fail, or N/A. "
    prompt = prompt & "oilWarningLight must be On or Off. "
    prompt = prompt & "inspectionNotes should summarize reported problems or additional observations. "
    prompt = prompt & "Use null for information that was not provided. "
    prompt = prompt & "Never assume an inspection item passes if it was not mentioned. "
    prompt = prompt & "All choice values must match the specified spelling and capitalization exactly. "
    prompt = prompt & "Do not include markdown, code fences, or explanatory text."

    ' Send the recording to Gemini.

    msgShowProgress("Speech to Fields", "Analyzing your recording...")

    r = ajaxSendRequestFromServer("GeminiMedia", prompt, ainfo.mimeType, ainfo.base64)

    msgHideProgress()

    ' Check for request errors.

    IF r.error
        msgShowBasic("Request Error", r.error)
        return
    ENDIF

    IF r.status != 200
        msgShowBasic("Gemini API Error", r.responseText)
        return
    ENDIF

    IF !r.responseText
        msgShowBasic("Empty Response", "Gemini did not return a response.")
        return
    ENDIF

    ' Parse the outer Gemini response.

    response = JSONparse(r.responseText)

    IF !isObj(response)
        msgShowBasic("Invalid Response", "The Gemini response could not be interpreted.")
        return
    ENDIF

    IF isDefined(response.error)
        msgShowBasic("Gemini API Error", r.responseText)
        return
    ENDIF

    ' Validate the response structure.

    IF !isArray(response.candidates)
        msgShowBasic("Unexpected Response", "Gemini did not return any response candidates.")
        return
    ENDIF

    IF len(response.candidates) == 0
        msgShowBasic("Unexpected Response", "Gemini did not return any response candidates.")
        return
    ENDIF

    candidate = response.candidates[0]

    IF !isObj(candidate)
        msgShowBasic("Unexpected Response", "The Gemini response candidate is invalid.")
        return
    ENDIF

    IF !isObj(candidate.content)
        msgShowBasic("Unexpected Response", "Gemini did not return any generated content.")
        return
    ENDIF

    content = candidate.content

    IF !isArray(content.parts)
        msgShowBasic("Unexpected Response", "Gemini did not return any content parts.")
        return
    ENDIF

    IF len(content.parts) == 0
        msgShowBasic("Unexpected Response", "Gemini returned empty content.")
        return
    ENDIF

    part = content.parts[0]

    IF !isObj(part)
        msgShowBasic("Unexpected Response", "The generated content is invalid.")
        return
    ENDIF

    IF !part.text
        msgShowBasic("Empty Response", "Gemini did not return any generated text.")
        return
    ENDIF

    resultText = part.text

    ' Remove optional Markdown code fences.

    IF substring(resultText, 0, 7) == "```json"
        resultText = substring(resultText, 7)
    ELSE
        IF substring(resultText, 0, 3) == "```"
            resultText = substring(resultText, 3)
        ENDIF
    ENDIF

    IF substring(resultText, -3) == "```"
        resultText = substring(resultText, 0, len(resultText) - 3)
    ENDIF

    ' Parse the structured inspection results.

    result = JSONparse(resultText)

    IF !isObj(result)
        msgShowBasic("Invalid Inspection Data", "Gemini did not return a valid inspection object. Please try again.")
        return
    ENDIF

    ' Update vehicle identification and mileage.

    IF isDefined(result.vehicleId)
        IF result.vehicleId != null
            #vehicleId = result.vehicleId
        ENDIF
    ENDIF

    IF isDefined(result.mileage)
        IF result.mileage != null
            IF isNumber(result.mileage)
                IF result.mileage >= 0
                    #mileage = result.mileage & ""
                ENDIF
            ENDIF
        ENDIF
    ENDIF

    ' Update fuel level.

    IF result.fuelLevel == "Empty"
        #fuelLevel = "Empty"
    ENDIF

    IF result.fuelLevel == "1/4"
        #fuelLevel = "1/4"
    ENDIF

    IF result.fuelLevel == "1/2"
        #fuelLevel = "1/2"
    ENDIF

    IF result.fuelLevel == "3/4"
        #fuelLevel = "3/4"
    ENDIF

    IF result.fuelLevel == "Full"
        #fuelLevel = "Full"
    ENDIF

    ' Update left front tire condition.

    IF result.leftFrontTire == "Pass"
        #leftFrontTire = "Pass"
    ENDIF

    IF result.leftFrontTire == "Fail"
        #leftFrontTire = "Fail"
    ENDIF

    IF result.leftFrontTire == "N/A"
        #leftFrontTire = "N/A"
    ENDIF

    ' Update right front tire condition.

    IF result.rightFrontTire == "Pass"
        #rightFrontTire = "Pass"
    ENDIF

    IF result.rightFrontTire == "Fail"
        #rightFrontTire = "Fail"
    ENDIF

    IF result.rightFrontTire == "N/A"
        #rightFrontTire = "N/A"
    ENDIF

    ' Update left rear tire condition.

    IF result.leftRearTire == "Pass"
        #leftRearTire = "Pass"
    ENDIF

    IF result.leftRearTire == "Fail"
        #leftRearTire = "Fail"
    ENDIF

    IF result.leftRearTire == "N/A"
        #leftRearTire = "N/A"
    ENDIF

    ' Update right rear tire condition.

    IF result.rightRearTire == "Pass"
        #rightRearTire = "Pass"
    ENDIF

    IF result.rightRearTire == "Fail"
        #rightRearTire = "Fail"
    ENDIF

    IF result.rightRearTire == "N/A"
        #rightRearTire = "N/A"
    ENDIF

    ' Update headlights.

    IF result.headlights == "Pass"
        #headlights = "Pass"
    ENDIF

    IF result.headlights == "Fail"
        #headlights = "Fail"
    ENDIF

    IF result.headlights == "N/A"
        #headlights = "N/A"
    ENDIF

    ' Update brake lights.

    IF result.brakeLights == "Pass"
        #brakeLights = "Pass"
    ENDIF

    IF result.brakeLights == "Fail"
        #brakeLights = "Fail"
    ENDIF

    IF result.brakeLights == "N/A"
        #brakeLights = "N/A"
    ENDIF

    ' Update oil warning light.

    IF result.oilWarningLight == "On"
        #oilWarningLight = "On"
    ENDIF

    IF result.oilWarningLight == "Off"
        #oilWarningLight = "Off"
    ENDIF

    ' Append additional inspection notes.

    IF isDefined(result.inspectionNotes)
        IF result.inspectionNotes != null
            IF result.inspectionNotes != ""
                IF #inspectionNotes
                    #inspectionNotes = #inspectionNotes & "; " & result.inspectionNotes
                ELSE
                    #inspectionNotes = result.inspectionNotes
                ENDIF
            ENDIF
        ENDIF
    ENDIF

    ' Remind the inspector to review the results.

    msgShowBasic("Inspection Updated", "Please review the populated fields before submitting your inspection.")

ENDON
