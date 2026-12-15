//
//  InterviewQuestionsViewModel.swift
//  Stajyeri
//
//  Mülakat soruları ekranının alan seçimi ve içerik durumu.
//

import Foundation
import Combine

@MainActor
final class InterviewQuestionsViewModel: ObservableObject {

    @Published var selectedField = ""

    var fieldQuestions: [InterviewQuestionItem] {
        guard !selectedField.isEmpty else { return [] }
        return InterviewQuestionsContent.questions(for: selectedField)
    }

    var generalQuestions: [InterviewQuestionItem] {
        InterviewQuestionsContent.generalQuestions
    }

    func clearField() {
        selectedField = ""
    }
}
