import Foundation

// MARK: - 대화 한 줄

struct DialogueLine {
    let isPartner: Bool
    let text: String
    let keywords: [String]
}

// MARK: - 시나리오

struct ScenarioData {
    let title: String
    let mood: String
    let partnerRole: String
    let goal: String
    let dialogue: [DialogueLine]
}

// MARK: - 전체 시나리오 목록

let scenarios: [ScenarioData] = [

    ScenarioData(
        title: "Appointment Change",
        mood: "🙂",
        partnerRole: "Clinic Receptionist",
        goal: "Reschedule your appointment",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, this is Green Clinic.\nHow can I help you?",    keywords: []),
            DialogueLine(isPartner: false, text: "Hi, I'd like to change my appointment.",               keywords: ["change", "appointment", "tomorrow"]),
            DialogueLine(isPartner: true,  text: "Sure.\nWhat date was your appointment?",               keywords: []),
            DialogueLine(isPartner: false, text: "It was tomorrow at 3 p.m.",                            keywords: ["tomorrow", "3 p.m.", "booking"]),
            DialogueLine(isPartner: true,  text: "When would you like to move it?",                      keywords: []),
            DialogueLine(isPartner: false, text: "Next Monday morning, if possible.",                    keywords: ["next Monday", "morning", "possible"]),
            DialogueLine(isPartner: true,  text: "That works.\nYou're booked for Monday at 10.",         keywords: []),
            DialogueLine(isPartner: false, text: "Thank you so much. See you then.",                     keywords: ["thank you", "see you", "Monday"]),
            DialogueLine(isPartner: true,  text: "Would you like a reminder text\nbefore the visit?",   keywords: []),
            DialogueLine(isPartner: false, text: "Yes, that would be helpful. Please send one.",         keywords: ["reminder", "text", "helpful"]),
            DialogueLine(isPartner: true,  text: "Great. Anything else\nI can help you with today?",    keywords: []),
            DialogueLine(isPartner: false, text: "No, that's all. Have a nice day.",                     keywords: ["that's all", "nice day", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Delivery Inquiry",
        mood: "😐",
        partnerRole: "Customer Support Agent",
        goal: "Confirm your delivery date",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, customer support.\nHow can I help?",            keywords: []),
            DialogueLine(isPartner: false, text: "Hi, I'm calling about my order.",                      keywords: ["order", "check", "delivery"]),
            DialogueLine(isPartner: true,  text: "Can I have your order number?",                        keywords: []),
            DialogueLine(isPartner: false, text: "Yes, it's 4521.",                                      keywords: ["order number", "4521", "here"]),
            DialogueLine(isPartner: true,  text: "Let me check that for you.\nPlease hold on a moment.", keywords: []),
            DialogueLine(isPartner: false, text: "Sure, no problem.",                                    keywords: ["Sure", "Wait", "Thanks"]),
            DialogueLine(isPartner: true,  text: "It's on the way.\nIt should arrive tomorrow.",         keywords: []),
            DialogueLine(isPartner: false, text: "Great, thank you for checking.",                       keywords: ["great", "thank you", "tomorrow"]),
            DialogueLine(isPartner: true,  text: "You're welcome. Anything else?",                       keywords: []),
            DialogueLine(isPartner: false, text: "No, that's all. Have a nice day.",                     keywords: ["that's all", "nice day", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Weekend Plan",
        mood: "😊",
        partnerRole: "Friend",
        goal: "Set a time to meet",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hey! What's up?",                                      keywords: []),
            DialogueLine(isPartner: false, text: "Hi, are you free this weekend?",                       keywords: ["free", "weekend", "meet"]),
            DialogueLine(isPartner: true,  text: "Saturday afternoon works for me.",                     keywords: []),
            DialogueLine(isPartner: false, text: "Great, let's meet at 2 p.m.",                          keywords: ["Saturday", "2 p.m.", "café"]),
            DialogueLine(isPartner: true,  text: "Sounds good.\nWhere should we meet?",                  keywords: []),
            DialogueLine(isPartner: false, text: "At the café near the station.",                        keywords: ["café", "station", "near"]),
            DialogueLine(isPartner: true,  text: "Perfect. See you then!",                               keywords: []),
            DialogueLine(isPartner: false, text: "See you! I'm looking forward to it.",                  keywords: ["see you", "thanks", "weekend"]),
            DialogueLine(isPartner: true,  text: "Do you want to grab lunch first?",                     keywords: []),
            DialogueLine(isPartner: false, text: "Sure, that sounds fun. Let's do that.",                keywords: ["lunch", "sounds good", "before"]),
            DialogueLine(isPartner: true,  text: "Nice! I'll text you the place later.",                 keywords: []),
            DialogueLine(isPartner: false, text: "Okay, talk to you soon. Bye!",                         keywords: ["text", "later", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Restaurant Reservation",
        mood: "🙂",
        partnerRole: "Restaurant Staff",
        goal: "Book a table",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, Luna Restaurant.\nHow can I help you?",           keywords: []),
            DialogueLine(isPartner: false, text: "Hi, I'd like to make a reservation.",                    keywords: ["reservation", "tonight", "table"]),
            DialogueLine(isPartner: true,  text: "Sure. For how many people?",                             keywords: []),
            DialogueLine(isPartner: false, text: "For two people.",                                        keywords: ["two", "people", "booking"]),
            DialogueLine(isPartner: true,  text: "What time would you like?",                              keywords: []),
            DialogueLine(isPartner: false, text: "Around 7 p.m., if possible.",                            keywords: ["7 p.m.", "evening", "possible"]),
            DialogueLine(isPartner: true,  text: "That works. May I have your name?",                      keywords: []),
            DialogueLine(isPartner: false, text: "It's Minji Kim.",                                        keywords: ["name", "Minji", "Kim"]),
            DialogueLine(isPartner: true,  text: "Great. Your table is booked.",                           keywords: []),
            DialogueLine(isPartner: false, text: "Thank you. See you tonight.",                            keywords: ["thank you", "see you", "tonight"]),
            DialogueLine(isPartner: true,  text: "You're welcome. Have a nice day.",                       keywords: []),
            DialogueLine(isPartner: false, text: "Thanks, you too. Bye.",                                  keywords: ["thanks", "you too", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Library Question",
        mood: "🙂",
        partnerRole: "Librarian",
        goal: "Ask about book availability",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, City Library.\nHow can I help?",                 keywords: []),
            DialogueLine(isPartner: false, text: "Hi, I'm looking for a book.",                           keywords: ["book", "check", "available"]),
            DialogueLine(isPartner: true,  text: "What title are you looking for?",                       keywords: []),
            DialogueLine(isPartner: false, text: "It's called \"Atomic Habits.\"",                        keywords: ["title", "Atomic Habits", "search"]),
            DialogueLine(isPartner: true,  text: "Let me check for you. Please wait.",                    keywords: []),
            DialogueLine(isPartner: false, text: "Sure, thank you.",                                      keywords: ["sure", "wait", "thanks"]),
            DialogueLine(isPartner: true,  text: "We have one copy available.",                           keywords: []),
            DialogueLine(isPartner: false, text: "Great, can I reserve it?",                              keywords: ["reserve", "copy", "great"]),
            DialogueLine(isPartner: true,  text: "Yes, it's reserved under your name.",                   keywords: []),
            DialogueLine(isPartner: false, text: "Thank you so much.",                                    keywords: ["thank you", "appreciate", "reserve"]),
            DialogueLine(isPartner: true,  text: "Pick it up within three days.",                         keywords: []),
            DialogueLine(isPartner: false, text: "Okay, I will. Bye.",                                    keywords: ["okay", "pick up", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Cancel Subscription",
        mood: "😐",
        partnerRole: "Service Agent",
        goal: "Cancel a subscription",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, BrightTV support.\nHow can I help?",             keywords: []),
            DialogueLine(isPartner: false, text: "Hi, I'd like to cancel my subscription.",               keywords: ["cancel", "subscription", "account"]),
            DialogueLine(isPartner: true,  text: "Can I ask why you want to cancel?",                     keywords: []),
            DialogueLine(isPartner: false, text: "I don't use it much.",                                  keywords: ["don't use", "anymore", "reason"]),
            DialogueLine(isPartner: true,  text: "I understand. May I have your email?",                  keywords: []),
            DialogueLine(isPartner: false, text: "It's minji@email.com.",                                 keywords: ["email", "account", "here"]),
            DialogueLine(isPartner: true,  text: "Okay, your subscription is canceled.",                  keywords: []),
            DialogueLine(isPartner: false, text: "Thank you for your help.",                              keywords: ["thank you", "help", "done"]),
            DialogueLine(isPartner: true,  text: "It will end this month.",                               keywords: []),
            DialogueLine(isPartner: false, text: "Okay, that's fine. Bye.",                               keywords: ["okay", "fine", "bye"]),
            DialogueLine(isPartner: true,  text: "Have a nice day.",                                      keywords: []),
            DialogueLine(isPartner: false, text: "You too.",                                              keywords: ["you too", "thanks", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Ask a Professor",
        mood: "😟",
        partnerRole: "Professor",
        goal: "Ask about an assignment",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, Professor Lee speaking.",                        keywords: []),
            DialogueLine(isPartner: false, text: "Hi, this is Minji from your class.",                   keywords: ["Minji", "class", "student"]),
            DialogueLine(isPartner: true,  text: "Yes, how can I help?",                                 keywords: []),
            DialogueLine(isPartner: false, text: "I have a question about the homework.",                keywords: ["homework", "question", "help"]),
            DialogueLine(isPartner: true,  text: "Which part is confusing?",                             keywords: []),
            DialogueLine(isPartner: false, text: "The last problem on page three.",                      keywords: ["last problem", "page three", "part"]),
            DialogueLine(isPartner: true,  text: "You need to write a short summary.",                   keywords: []),
            DialogueLine(isPartner: false, text: "Oh, I understand now. Thank you.",                     keywords: ["understand", "summary", "thanks"]),
            DialogueLine(isPartner: true,  text: "The deadline is Friday.",                              keywords: []),
            DialogueLine(isPartner: false, text: "Okay, I'll finish it by then.",                        keywords: ["Friday", "finish", "deadline"]),
            DialogueLine(isPartner: true,  text: "Good luck.",                                           keywords: []),
            DialogueLine(isPartner: false, text: "Thank you. Goodbye.",                                  keywords: ["thank you", "goodbye", "bye"]),
        ]
    ),

    ScenarioData(
        title: "Ask About Opening Hours",
        mood: "🙂",
        partnerRole: "Store Staff",
        goal: "Check store hours",
        dialogue: [
            DialogueLine(isPartner: true,  text: "Hello, Sunny Pharmacy.",                               keywords: []),
            DialogueLine(isPartner: false, text: "Hi, what time do you close today?",                   keywords: ["close", "today", "time"]),
            DialogueLine(isPartner: true,  text: "We close at 9 p.m.",                                  keywords: []),
            DialogueLine(isPartner: false, text: "Okay, are you open tomorrow morning?",                keywords: ["tomorrow", "morning", "open"]),
            DialogueLine(isPartner: true,  text: "Yes, from 9 a.m.",                                    keywords: []),
            DialogueLine(isPartner: false, text: "Great, I'll visit then.",                              keywords: ["visit", "tomorrow", "great"]),
            DialogueLine(isPartner: true,  text: "Do you need anything reserved?",                      keywords: []),
            DialogueLine(isPartner: false, text: "No, that's okay.",                                    keywords: ["no", "okay", "thanks"]),
            DialogueLine(isPartner: true,  text: "See you tomorrow.",                                   keywords: []),
            DialogueLine(isPartner: false, text: "Thank you. Bye.",                                     keywords: ["thank you", "tomorrow", "bye"]),
            DialogueLine(isPartner: true,  text: "Have a good evening.",                                keywords: []),
            DialogueLine(isPartner: false, text: "You too. Bye.",                                       keywords: ["you too", "evening", "bye"]),
        ]
    ),
]
