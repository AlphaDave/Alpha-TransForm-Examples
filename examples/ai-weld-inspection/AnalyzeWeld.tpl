ON *button_AnalyzeWeld

    ' Check that a photograph has been supplied

    if !#WeldPhoto
        msgShowWarning("No Photo", "Please take a photograph first.")
        return
    endif

    ' Display progress message

    msgShowProgress("AI Weld Inspection", "Analyzing weld photograph. Please wait...")

    ' Convert photograph to Base64

    photoData = imageAsBase64(#WeldPhoto)

    if !photoData
        msgHideProgress()
        msgShowWarning("Image Error", "Unable to encode the photograph.")
        return
    endif

    ' Extract MIME type and Base64 data

    semicolonPos = indexOf(photoData, ";")
    commaPos = indexOf(photoData, ",")

    mimeType = substring(photoData, 5, semicolonPos)
    base64Data = substring(photoData, commaPos + 1)

    ' Construct the AI prompt

    prompt = "You are assisting with a visual weld quality inspection."

    prompt = prompt & " First determine whether the photograph contains a clearly identifiable weld that can be visually evaluated."

    prompt = prompt & " Evaluate bead consistency, uniformity, visible porosity, undercutting, spatter, visible cracks, burn-through, and overall visible workmanship."

    prompt = prompt & " Assign an integer visual quality score from 1 to 10, where 10 represents excellent visible workmanship and 1 represents very poor visible workmanship."

    prompt = prompt & " Classify the visual assessment as Acceptable Appearance, Needs Review, or Visible Defects."

    prompt = prompt & " Distinguish clearly visible defects from suspected defects."

    prompt = prompt & " Do not make unsupported conclusions about internal defects, penetration, structural integrity, or compliance with welding standards."

    prompt = prompt & " Return a single valid JSON object with the following properties:"

    prompt = prompt & " weldDetected: Boolean indicating whether an identifiable weld can be evaluated."

    prompt = prompt & " qualityScore: Integer from 1 to 10, or 0 if the image cannot be evaluated."

    prompt = prompt & " assessment: A short visual assessment."

    prompt = prompt & " defects: A concise description of visible or suspected defects."

    prompt = prompt & " inspectionNotes: Professional inspection notes and recommendations for further review."

    prompt = prompt & " If the image cannot be evaluated, explain why in inspectionNotes."

    prompt = prompt & " Return only valid JSON. Do not include Markdown, code fences, or introductory text."

    ' Send the photograph and prompt to Gemini

    r = ajaxSendRequestFromServer("GeminiMedia", prompt, mimeType, base64Data)

    ' Remove the progress message

    msgHideProgress()

    ' Check for request errors

    if r.error
        msgShowWarning("Request Error", r.error)
        return
    endif

    ' Parse the outer Gemini response

    response = JSONparse(r.responseText)

    if !isObj(response)
        msgShowWarning("Response Error", "Gemini did not return a valid JSON response.")
        return
    endif

    ' Check for Gemini API errors

    if isDefined(response.error)
        msgShowWarning("Gemini Error", response.error.message)
        return
    endif

    ' Extract the AI-generated text

    resultText = response.candidates[0].content.parts[0].text

    if !resultText
        msgShowWarning("Response Error", "Gemini did not return an inspection result.")
        return
    endif

    ' Remove Markdown code fences if present

    if indexOf(resultText, "```json") == 0
        resultText = substring(resultText, 7)
    elseif indexOf(resultText, "```") == 0
        resultText = substring(resultText, 3)
    endif

    fencePos = indexOf(resultText, "```")

    if fencePos >= 0
        resultText = substring(resultText, 0, fencePos)
    endif

    ' Parse the inspection results

    inspection = JSONparse(resultText)

    if !isObj(inspection)
        msgShowWarning("Inspection Error", resultText)
        return
    endif

    ' Check whether a weld was detected

    if !inspection.weldDetected
        #QualityScore = ""
        #Assessment = "Unable to Evaluate"
        #Defects = ""
        #InspectionNotes = inspection.inspectionNotes

        msgShowWarning("Unable to Evaluate", inspection.inspectionNotes)
        return
    endif

    ' Validate the quality score

    if !isNumber(inspection.qualityScore)
        msgShowWarning("Inspection Error", "Gemini returned an invalid quality score.")
        return
    endif

    if inspection.qualityScore < 1
        msgShowWarning("Inspection Error", "Quality score is outside the expected range.")
        return
    endif

    if inspection.qualityScore > 10
        msgShowWarning("Inspection Error", "Quality score is outside the expected range.")
        return
    endif

    ' Populate the form fields

    #QualityScore = inspection.qualityScore
    #Assessment = inspection.assessment
    #Defects = inspection.defects
    #InspectionNotes = inspection.inspectionNotes

ENDON
