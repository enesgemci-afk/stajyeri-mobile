//
//  JobSearchResultView.swift
//  Stajyeri
//
//  Ana Sayfa aramasından veya "Tümünü Gör" bağlantısından açılan
//  ilan listesi (mevcut NavigationStack içinde çalışır).
//

import SwiftUI

struct JobSearchResultView: View {

    private let initialQuery: String
    @StateObject private var viewModel = JobListViewModel()

    init(initialQuery: String = "") {
        self.initialQuery = initialQuery
    }

    var body: some View {
        JobListContent(viewModel: viewModel)
            .navigationTitle(initialQuery.isEmpty ? "Tüm İlanlar" : "Arama Sonuçları")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if viewModel.filter.searchText.isEmpty {
                    viewModel.filter.searchText = initialQuery
                }
            }
    }
}