class ConsentParagraph {
  const ConsentParagraph({required this.text, this.bullet = false});

  final String text;
  final bool bullet;
}

const String consentVersion = 'PROCEDURE-1.0';

// TODO: The team must verify this wording before release.
// An empty set means the consent applies to every booking by default.
// TODO: Limit this to specific service groups later, such as X-Ray (service_group_id 1).
const Set<String> requireConsentForGroupIds = <String>{};

const List<ConsentParagraph> consentParagraphs = [
  ConsentParagraph(
    text:
        'I /the patient, do hereby agree, and give my consent for undergoing an X-ray diagnostic procedure(s) for myself/the patient conducted by the radio-technician provided by X-Rai, and Acknowledge that:',
  ),
  ConsentParagraph(
    bullet: true,
    text:
        'I have been made aware of the reason(s), risks, benefits, and all complications, that could arise during, or after the procedure. I have also been informed of the alternatives – if any- available for this procedure, along with the advantages and disadvantages of the same.',
  ),
  ConsentParagraph(
    bullet: true,
    text:
        'For Female Patients: I declare that I/the patient am/is NOT pregnant at this point of time, and have no reason to suspect I am/is pregnant. I understand that if I/ the patient, withhold the fact that I/ the patient is pregnant at the time when specifically asked, it will harm the foetus/baby, and the responsibility for causing of this harm lies with me.',
  ),
  ConsentParagraph(
    text:
        'I have been made aware that X-Rays causes radiation exposure that is harmful, but without which, its not be able to bring out structural detail of various body parts required for imaging, and reporting leading to an impact on the future course of my/patient care.',
  ),
  ConsentParagraph(
    bullet: true,
    text:
        'I acknowledge I receive no guarantees regarding the benefits to be realized or the consequences of this procedure.',
  ),
  ConsentParagraph(
    bullet: true,
    text:
        'I acknowledge that I have read the above information in a language I understand, and fully understand the above information. I also understand, that I have the opportunity & right to ask questions pertaining to the test that I am going to undergo, and have asked these questions, that they have been answered to my satisfaction by the radio technician in a language that I fully comprehend and understand.',
  ),
  ConsentParagraph(
    bullet: true,
    text: 'I affirm that this consent is given by me in my full senses.',
  ),
];

// TODO: Confirm whether additional consent text follows the source excerpt.
