//
//  JobFilter.swift
//  Stajyeri
//
//  İlan filtreleri — filtreleme İSTEMCİDE yapılır (API_CONTRACT.md §4.1).
//

import Foundation

struct JobFilter: Equatable {

    // MARK: - Filtre alanları

    /// Serbest metin araması (tr-TR, büyük/küçük harf ve aksan duyarsız).
    var searchText: String = ""
    /// Meslek alanı — çoklu chip seçimi.
    var selectedFields: Set<String> = []
    /// Staj modeli (program_type). nil = Tümü.
    var programType: String? = nil
    /// Şehir. nil = Tümü.
    var city: String? = nil
    /// İlçe (şehir seçimine göre dinamik). nil = Tümü.
    var district: String? = nil
    /// Yayın tarihi.
    var dateRange: DateRange = .all
    /// Sıralama.
    var sortOrder: SortOrder = .newest

    enum DateRange: String, CaseIterable, Identifiable {
        case all = "Tümü"
        case today = "Bugün"
        case last7 = "7 gün"
        case last30 = "30 gün"

        var id: String { rawValue }

        /// Kaç günlük pencere? (today = 24 saat)
        var days: Double? {
            switch self {
            case .all: return nil
            case .today: return 1
            case .last7: return 7
            case .last30: return 30
            }
        }
    }

    enum SortOrder: String, CaseIterable, Identifiable {
        case newest = "En Yeni"
        case oldest = "En Eski"

        var id: String { rawValue }
    }

    // MARK: - Durum

    var activeFilterCount: Int {
        var count = 0
        if !searchText.trimmingCharacters(in: .whitespaces).isEmpty { count += 1 }
        if !selectedFields.isEmpty { count += 1 }
        if programType != nil { count += 1 }
        if city != nil { count += 1 }
        if district != nil { count += 1 }
        if dateRange != .all { count += 1 }
        if sortOrder != .newest { count += 1 }
        return count
    }

    var hasActiveFilters: Bool { activeFilterCount > 0 }

    mutating func reset() {
        searchText = ""
        selectedFields = []
        programType = nil
        city = nil
        district = nil
        dateRange = .all
        sortOrder = .newest
    }

    // MARK: - Filtreleme (istemci tarafı)

    func apply(to jobs: [JobPost]) -> [JobPost] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        let filtered = jobs.filter { job in
            // Serbest metin: başlık, açıklama, alan, şehir, ilçe, işletme adı
            if !query.isEmpty {
                let haystacks = [
                    job.title,
                    job.description ?? "",
                    job.fieldName ?? "",
                    job.city ?? "",
                    job.district ?? "",
                    job.companyDetails?.companyName ?? ""
                ]
                let matchesText = haystacks.contains { $0.matches(searchQuery: query) }
                if !matchesText { return false }
            }

            // Meslek alanı (çoklu seçim)
            if !selectedFields.isEmpty {
                guard let fieldName = job.fieldName, selectedFields.contains(fieldName) else {
                    return false
                }
            }

            // Staj modeli
            if let programType, job.programType != programType {
                return false
            }

            // Şehir (büyük/küçük harf duyarsız)
            if let city {
                guard let jobCity = job.city,
                      jobCity.caseInsensitiveCompare(city) == .orderedSame else {
                    return false
                }
            }

            // İlçe
            if let district {
                guard let jobDistrict = job.district,
                      jobDistrict.caseInsensitiveCompare(district) == .orderedSame else {
                    return false
                }
            }

            // Yayın tarihi
            if let days = dateRange.days {
                guard let createdAt = job.createdAt else { return false }
                let window: TimeInterval = days * 24 * 60 * 60
                if Date().timeIntervalSince(createdAt) > window {
                    return false
                }
            }

            return true
        }

        // Sıralama
        switch sortOrder {
        case .newest:
            return filtered.sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
        case .oldest:
            return filtered.sorted { ($0.createdAt ?? .distantPast) < ($1.createdAt ?? .distantPast) }
        }
    }

    // MARK: - Dinamik ilçe listesi

    /// Seçilen şehirdeki ilanlardan ilçe listesi üretir (şehir seçimine göre dinamik).
    static func districts(for city: String?, in jobs: [JobPost]) -> [String] {
        guard let city else { return [] }
        let names = jobs.compactMap { job -> String? in
            guard let jobCity = job.city,
                  jobCity.caseInsensitiveCompare(city) == .orderedSame,
                  let district = job.district,
                  !district.isEmpty else {
                return nil
            }
            return district
        }
        return Array(Set(names)).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }
}