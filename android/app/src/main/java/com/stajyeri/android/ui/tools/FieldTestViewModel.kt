package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class FieldTestState(
    val questionIndex: Int = 0,
    val answers: List<Int> = emptyList(),
    val finished: Boolean = false,
    val results: List<FieldTestResult> = emptyList(),
)

class FieldTestViewModel : ViewModel() {

    val questions: List<FieldTestQuestion> = FieldTest.questions

    private val _state = MutableStateFlow(FieldTestState())
    val state: StateFlow<FieldTestState> = _state.asStateFlow()

    fun selectAnswer(optionIndex: Int) {
        val current = _state.value
        if (current.finished) return
        val answers = current.answers + optionIndex
        val nextIndex = current.questionIndex + 1
        if (nextIndex >= questions.size) {
            _state.value = current.copy(
                answers = answers,
                questionIndex = current.questionIndex,
                finished = true,
                results = score(answers),
            )
        } else {
            _state.value = current.copy(answers = answers, questionIndex = nextIndex)
        }
    }

    fun goBack() {
        val current = _state.value
        if (current.answers.isEmpty()) return
        _state.value = current.copy(
            answers = current.answers.dropLast(1),
            questionIndex = (current.questionIndex - 1).coerceAtLeast(0),
            finished = false,
            results = emptyList(),
        )
    }

    fun restart() {
        _state.value = FieldTestState()
    }

    private fun score(answers: List<Int>): List<FieldTestResult> {
        val totals = mutableMapOf<String, Int>()
        answers.forEachIndexed { questionIndex, optionIndex ->
            val option = questions.getOrNull(questionIndex)?.options?.getOrNull(optionIndex)
            option?.points?.forEach { (field, point) ->
                totals[field] = (totals[field] ?: 0) + point
            }
        }
        if (totals.isEmpty()) return emptyList()
        val topScore = totals.values.maxOrNull() ?: 0
        return totals.entries
            .sortedByDescending { it.value }
            .take(3)
            .map { (field, score) ->
                FieldTestResult(
                    field = field,
                    group = FieldTest.groupOf(field),
                    score = score,
                    percent = if (topScore > 0) (score * 100 / topScore) else 0,
                )
            }
    }
}