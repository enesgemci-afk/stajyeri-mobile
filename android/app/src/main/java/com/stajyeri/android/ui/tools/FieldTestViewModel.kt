package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class FieldTestState(
    val questionIndex: Int = 0,
    /** Soru id → seçilen seçenek indeksi. */
    val answers: Map<Int, Int> = emptyMap(),
    val finished: Boolean = false,
    val results: List<FieldTestGroupResult> = emptyList(),
)

class FieldTestViewModel : ViewModel() {

    val questions: List<FieldTestQuestion> = FieldTest.questions

    private val _state = MutableStateFlow(FieldTestState())
    val state: StateFlow<FieldTestState> = _state.asStateFlow()

    /**
     * Cevabı kaydeder. Geri gidip cevap değiştirildiğinde eski puan
     * kalmasın diye skorlar her seçimde cevaplardan yeniden hesaplanır.
     */
    fun selectAnswer(questionId: Int, optionIndex: Int) {
        val current = _state.value
        if (current.finished) return

        val answers = current.answers + (questionId to optionIndex)
        val scores = FieldTest.score(answers)
        val nextIndex = current.questionIndex + 1

        if (nextIndex >= questions.size) {
            _state.value = current.copy(
                answers = answers,
                questionIndex = current.questionIndex,
                finished = true,
                results = FieldTest.topGroups(scores),
            )
        } else {
            _state.value = current.copy(answers = answers, questionIndex = nextIndex)
        }
    }

    fun goBack() {
        val current = _state.value
        if (current.questionIndex <= 0) return
        _state.value = current.copy(
            questionIndex = current.questionIndex - 1,
            finished = false,
        )
    }

    fun restart() {
        _state.value = FieldTestState()
    }

    /** Sonuç ekranında önerilen MESEM alanları (ilk 3). */
    fun recommendedFields(): List<String> = FieldTest.recommendedFields(_state.value.results)
}
