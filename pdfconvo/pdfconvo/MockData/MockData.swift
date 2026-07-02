//
//  MockData.swift
//  pdfconvo
//
//  Sample content so every screen renders with realistic data while the AI
//  service layer is not yet wired up.
//

import SwiftUI

enum MockData {
    static let documents: [StudyDocument] = [photosynthesis, neuralNetworks, frenchRevolution]

    // MARK: Biology

    static let photosynthesis = StudyDocument(
        title: "Photosynthesis & Cellular Respiration",
        subject: "Biology",
        kind: .pdf,
        pageCount: 24,
        dateAdded: Date().addingTimeInterval(-86_400 * 2),
        progress: 0.65,
        summary: Summary(
            overview: "Photosynthesis converts light energy into chemical energy stored in glucose, while cellular respiration releases that energy for the cell to use. Together they form the energy cycle that powers nearly all life on Earth.",
            chapters: [
                ChapterSummary(title: "Light-Dependent Reactions", text: "Occur in the thylakoid membranes. Chlorophyll absorbs light, water is split, and ATP and NADPH are produced while oxygen is released as a by-product."),
                ChapterSummary(title: "The Calvin Cycle", text: "Takes place in the stroma. Uses ATP and NADPH to fix carbon dioxide into glucose through a series of enzyme-driven steps."),
                ChapterSummary(title: "Cellular Respiration", text: "Glucose is broken down in glycolysis, the Krebs cycle, and the electron transport chain to produce ATP, the cell's energy currency.")
            ],
            keyPoints: [
                "Photosynthesis stores energy; respiration releases it.",
                "Chlorophyll is the key light-absorbing pigment.",
                "Oxygen is a by-product of splitting water.",
                "ATP is the universal energy currency of cells."
            ]
        ),
        explanation: Explanation(
            simple: "Think of a plant as a tiny solar-powered kitchen. It takes sunlight, water, and air, then cooks up sugar for food. Later, every living cell 'burns' that sugar to get the energy it needs to work.",
            realWorldExample: "It's like charging a power bank (photosynthesis) during the day and then using it to charge your phone at night (respiration).",
            steps: [
                "Sunlight hits the leaf and is absorbed by chlorophyll.",
                "Water is split, releasing oxygen into the air.",
                "Carbon dioxide is captured from the air.",
                "Energy and carbon are combined to build glucose.",
                "Cells later break glucose down to release usable energy (ATP)."
            ]
        ),
        flashcards: [
            Flashcard(front: "Where do the light-dependent reactions occur?", back: "In the thylakoid membranes of the chloroplast."),
            Flashcard(front: "What gas is released during photosynthesis?", back: "Oxygen, from the splitting of water molecules."),
            Flashcard(front: "What is the energy currency of the cell?", back: "ATP (adenosine triphosphate)."),
            Flashcard(front: "What does the Calvin cycle produce?", back: "Glucose, by fixing carbon dioxide using ATP and NADPH.")
        ],
        quiz: [
            QuizQuestion(
                prompt: "Which pigment is mainly responsible for absorbing light in photosynthesis?",
                options: ["Hemoglobin", "Chlorophyll", "Melanin", "Keratin"],
                correctIndex: 1,
                explanation: "Chlorophyll, found in chloroplasts, absorbs light energy to drive photosynthesis."
            ),
            QuizQuestion(
                prompt: "What is the main product of the Calvin cycle?",
                options: ["Oxygen", "Water", "Glucose", "Carbon dioxide"],
                correctIndex: 2,
                explanation: "The Calvin cycle fixes CO₂ into glucose using ATP and NADPH."
            ),
            QuizQuestion(
                prompt: "Cellular respiration primarily produces which molecule?",
                options: ["DNA", "ATP", "Chlorophyll", "Cellulose"],
                correctIndex: 1,
                explanation: "Respiration breaks down glucose to generate ATP, the cell's usable energy."
            )
        ],
        revision: RevisionSheet(
            headline: "Energy flows: Sun → Glucose → ATP",
            mustKnow: [
                "Photosynthesis: 6CO₂ + 6H₂O + light → C₆H₁₂O₆ + 6O₂",
                "Light reactions make ATP + NADPH; Calvin cycle makes glucose.",
                "Respiration reverses the equation to release energy.",
                "Mitochondria = respiration; Chloroplast = photosynthesis."
            ],
            formulas: [
                Formula(name: "Photosynthesis", expression: "6CO₂ + 6H₂O + light → C₆H₁₂O₆ + 6O₂"),
                Formula(name: "Respiration", expression: "C₆H₁₂O₆ + 6O₂ → 6CO₂ + 6H₂O + ATP")
            ]
        ),
        mindMap: MindMap(
            central: "Energy in Cells",
            branches: [
                MindMapBranch(label: "Photosynthesis", color: .green, children: ["Light reactions", "Calvin cycle", "Chloroplast"]),
                MindMapBranch(label: "Respiration", color: .red, children: ["Glycolysis", "Krebs cycle", "Mitochondria"]),
                MindMapBranch(label: "Molecules", color: .blue, children: ["ATP", "NADPH", "Glucose", "Oxygen"])
            ]
        )
    )

    // MARK: Computer Science

    static let neuralNetworks = StudyDocument(
        title: "Introduction to Neural Networks",
        subject: "Computer Science",
        kind: .notes,
        pageCount: 18,
        dateAdded: Date().addingTimeInterval(-86_400 * 5),
        progress: 0.3,
        summary: Summary(
            overview: "A neural network is a model loosely inspired by the brain. It learns patterns from data by adjusting the strengths (weights) of connections between simple units called neurons.",
            chapters: [
                ChapterSummary(title: "The Neuron", text: "Each neuron takes inputs, multiplies them by weights, adds a bias, and passes the result through an activation function."),
                ChapterSummary(title: "Forward Propagation", text: "Data flows from the input layer through hidden layers to the output layer, producing a prediction."),
                ChapterSummary(title: "Training", text: "A loss function measures error, and backpropagation with gradient descent updates the weights to reduce it.")
            ],
            keyPoints: [
                "Neurons are weighted sums passed through an activation function.",
                "Hidden layers let the network learn complex patterns.",
                "Backpropagation adjusts weights to minimize error.",
                "More data and layers can improve accuracy but risk overfitting."
            ]
        ),
        explanation: Explanation(
            simple: "Imagine a team of people passing notes. Each person tweaks the message a little based on what they think matters, and over many rounds the team gets really good at guessing the right answer.",
            realWorldExample: "It's how your phone recognizes your face or how email filters learn to spot spam.",
            steps: [
                "Feed input numbers into the network.",
                "Each neuron weighs and combines its inputs.",
                "An activation function decides how strongly it fires.",
                "The output is compared to the correct answer.",
                "Weights are nudged to make the next guess better."
            ]
        ),
        flashcards: [
            Flashcard(front: "What does an activation function do?", back: "It introduces non-linearity, letting the network learn complex patterns."),
            Flashcard(front: "What is backpropagation?", back: "An algorithm that propagates error backward to update weights via gradient descent."),
            Flashcard(front: "What is overfitting?", back: "When a model memorizes training data and performs poorly on new data.")
        ],
        quiz: [
            QuizQuestion(
                prompt: "What is adjusted during training to reduce error?",
                options: ["The inputs", "The weights", "The labels", "The hardware"],
                correctIndex: 1,
                explanation: "Training updates the connection weights to minimize the loss."
            ),
            QuizQuestion(
                prompt: "Why are activation functions important?",
                options: ["They store data", "They add non-linearity", "They label inputs", "They draw graphs"],
                correctIndex: 1,
                explanation: "Without non-linear activations, the network could only learn linear relationships."
            )
        ],
        revision: RevisionSheet(
            headline: "Inputs → Weights → Activation → Output → Learn",
            mustKnow: [
                "Neuron output = activation(Σ(weight × input) + bias).",
                "Layers: input → hidden → output.",
                "Loss measures error; gradient descent reduces it.",
                "Regularization helps prevent overfitting."
            ],
            formulas: [
                Formula(name: "Neuron", expression: "y = f( Σ wᵢxᵢ + b )"),
                Formula(name: "Gradient step", expression: "w ← w − η · ∂L/∂w")
            ]
        ),
        mindMap: MindMap(
            central: "Neural Networks",
            branches: [
                MindMapBranch(label: "Structure", color: .purple, children: ["Neuron", "Layers", "Weights", "Bias"]),
                MindMapBranch(label: "Learning", color: .orange, children: ["Loss", "Backprop", "Gradient descent"]),
                MindMapBranch(label: "Uses", color: .teal, children: ["Vision", "Language", "Recommendation"])
            ]
        )
    )

    // MARK: History

    static let frenchRevolution = StudyDocument(
        title: "The French Revolution",
        subject: "History",
        kind: .pdf,
        pageCount: 31,
        dateAdded: Date().addingTimeInterval(-86_400 * 9),
        progress: 0.0,
        summary: Summary(
            overview: "The French Revolution (1789–1799) overthrew the monarchy, challenged the power of the aristocracy and church, and spread ideas of liberty, equality, and citizenship across Europe.",
            chapters: [
                ChapterSummary(title: "Causes", text: "Heavy taxation, food shortages, financial crisis, and Enlightenment ideas fueled widespread discontent."),
                ChapterSummary(title: "The Revolution Begins", text: "The storming of the Bastille in 1789 became a symbol of the people's uprising against royal authority."),
                ChapterSummary(title: "Aftermath", text: "The monarchy fell, the Reign of Terror followed, and eventually Napoleon rose to power.")
            ],
            keyPoints: [
                "Slogan: Liberty, Equality, Fraternity.",
                "Storming of the Bastille — 14 July 1789.",
                "The Reign of Terror was led by Robespierre.",
                "Napoleon Bonaparte rose from the revolution's chaos."
            ]
        ),
        explanation: Explanation(
            simple: "The ordinary people of France were hungry, overtaxed, and tired of kings and nobles living in luxury. So they rose up, removed the king, and tried to build a country run by its citizens.",
            realWorldExample: "Think of employees fed up with unfair bosses banding together to completely restructure the company.",
            steps: [
                "Financial crisis and hunger spread anger.",
                "Enlightenment ideas inspire talk of rights.",
                "People storm the Bastille in 1789.",
                "The monarchy is abolished.",
                "Years of upheaval end with Napoleon's rise."
            ]
        ),
        flashcards: [
            Flashcard(front: "When was the Bastille stormed?", back: "14 July 1789."),
            Flashcard(front: "What was the revolution's slogan?", back: "Liberty, Equality, Fraternity."),
            Flashcard(front: "Who led the Reign of Terror?", back: "Maximilien Robespierre.")
        ],
        quiz: [
            QuizQuestion(
                prompt: "What event symbolically began the French Revolution?",
                options: ["The coronation of Napoleon", "The storming of the Bastille", "The Treaty of Versailles", "The Battle of Waterloo"],
                correctIndex: 1,
                explanation: "The storming of the Bastille on 14 July 1789 marked the start of the revolution."
            ),
            QuizQuestion(
                prompt: "Which leader is associated with the Reign of Terror?",
                options: ["Louis XVI", "Robespierre", "Voltaire", "Charlemagne"],
                correctIndex: 1,
                explanation: "Robespierre led the radical phase known as the Reign of Terror."
            )
        ],
        revision: RevisionSheet(
            headline: "1789–1799: From monarchy to republic to Napoleon",
            mustKnow: [
                "Causes: debt, taxes, hunger, Enlightenment ideas.",
                "1789: Storming of the Bastille.",
                "Slogan: Liberty, Equality, Fraternity.",
                "Ended with Napoleon seizing power."
            ],
            formulas: []
        ),
        mindMap: MindMap(
            central: "French Revolution",
            branches: [
                MindMapBranch(label: "Causes", color: .red, children: ["Debt", "Taxes", "Hunger", "Enlightenment"]),
                MindMapBranch(label: "Events", color: .blue, children: ["Bastille", "Republic", "Terror"]),
                MindMapBranch(label: "Outcome", color: .green, children: ["End of monarchy", "Napoleon", "New rights"])
            ]
        )
    )

    // MARK: Chat

    static func sampleConversation(for document: StudyDocument) -> [ChatMessage] {
        [
            ChatMessage(isUser: false, text: "Hi! I've read through \"\(document.title)\". Ask me anything about it and I'll explain in simple terms. 📘"),
            ChatMessage(isUser: true, text: "Can you explain the main idea in one sentence?"),
            ChatMessage(isUser: false, text: document.summary.overview)
        ]
    }
}
