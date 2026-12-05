import SwiftUI
import Charts

struct IdentifiableUUID: Identifiable {
    var id: UUID
}

struct DogDetailView: View {
    @Bindable var store: DogStore
    var dogId: UUID
    var initialTab: DetailTab = .habits
    
    @State private var selectedTab: DetailTab
    
    init(store: DogStore, dogId: UUID, initialTab: DetailTab = .habits) {
        self.store = store
        self.dogId = dogId
        self.initialTab = initialTab
        _selectedTab = State(initialValue: initialTab)
    }
    
    @State private var showingAddHabitSheet = false
    @State private var showingLogWeightSheet = false
    @State private var showingLogVetSheet = false
    @State private var showingEditDogSheet = false
    @State private var showingDeleteAlert = false
    @State private var showingAddMedSheet = false
    @State private var showingAddAllergyAlert = false
    @State private var newAllergyName = ""
    @State private var selectedHabitForDetail: IdentifiableUUID? = nil
    
    @State private var showingRoutineSummarySheet = false
    @State private var medicationToEdit: Medication? = nil
    
    @Environment(\.dismiss) private var dismiss
    
    enum DetailTab: String, CaseIterable, Identifiable {
        case habits = "Habits"
        case health = "Weight"
        case medical = "Medical"
        
        var id: String { rawValue }
        
        var icon: String {
            switch self {
            case .habits: return "checklist"
            case .health: return "scalemass.fill"
            case .medical: return "cross.case.fill"
            }
        }
    }
    
    private var currentDog: Dog? {
        store.dogs.first(where: { $0.id == dogId })
    }
    
    var body: some View {
        Group {
            if let dog = currentDog {
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Profile Card
                        headerCard(for: dog)
                        
                        // Tab Selector
                        tabPicker
                        
                        // Tab Content
                        switch selectedTab {
                        case .habits:
                            habitsSection(for: dog)
                        case .health:
                            healthSection(for: dog)
                        case .medical:
                            medicalSection(for: dog)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
                .background(DogTheme.backgroundWhite)
                .navigationTitle(dog.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button {
                                showingEditDogSheet = true
                            } label: {
                                Label("Edit Dog", systemImage: "pencil")
                            }
                            
                            Divider()
                            
                            Button(role: .destructive) {
                                showingDeleteAlert = true
                            } label: {
                                Label("Delete Dog", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .font(.body)
                                .foregroundStyle(DogTheme.primaryBlue)
                        }
                    }
                }
                .sheet(isPresented: $showingEditDogSheet) {
                    AddDogView(dogToEdit: dog, initialWeightUnit: store.preferredWeightUnit) { updatedDog in
                        store.updateDog(updatedDog)
                    }
                }
                .sheet(isPresented: $showingAddHabitSheet) {
                    AddHabitSheet { newHabit in
                        store.addHabit(to: dog.id, habit: newHabit)
                    }
                }
                .sheet(isPresented: $showingLogWeightSheet) {
                    LogWeightSheet(currentWeightKg: dog.latestWeight, initialUnit: store.preferredWeightUnit) { newLog in
                        store.addWeightLog(to: dog.id, log: newLog)
                    }
                }
                .sheet(isPresented: $showingLogVetSheet) {
                    LogVetVisitSheet { newVisit in
                        store.addVetVisit(to: dog.id, visit: newVisit)
                    }
                }
                .sheet(isPresented: $showingAddMedSheet) {
                    MedicationFormSheet { newMed in
                        store.addMedication(to: dog.id, medication: newMed)
                    }
                }
                .sheet(item: $medicationToEdit) { med in
                    MedicationFormSheet(medicationToEdit: med) { updatedMed in
                        store.updateMedication(for: dog.id, medication: updatedMed)
                    }
                }
                .sheet(item: $selectedHabitForDetail) { item in
                    HabitDetailSheet(dogId: dog.id, habitId: item.id, store: store)
                }
                .sheet(isPresented: $showingRoutineSummarySheet) {
                    RoutineSummarySheetView(store: store, dogId: dog.id)
                }
                .alert("Delete \(dog.name)?", isPresented: $showingDeleteAlert) {
                    Button("Cancel", role: .cancel) {}
                    Button("Delete", role: .destructive) {
                        store.deleteDog(dog)
                        dismiss()
                    }
                } message: {
                    Text("Are you sure you want to remove \(dog.name) and all recorded health history?")
                }
                .alert("Add Allergy / Sensitivity", isPresented: $showingAddAllergyAlert) {
                    TextField("e.g. Chicken, Beef, Grass pollen", text: $newAllergyName)
                    Button("Cancel", role: .cancel) {
                        newAllergyName = ""
                    }
                    Button("Add") {
                        let trimmed = newAllergyName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            store.addAllergy(to: dog.id, allergy: trimmed)
                        }
                        newAllergyName = ""
                    }
                } message: {
                    Text("Enter an allergy, sensitivity, or food intolerance for \(dog.name).")
                }
            } else {
                ContentUnavailableView("Dog Not Found", systemImage: "pawprint.fill")
            }
        }
    }
    
    // MARK: - Header Profile Card
    
    private func headerCard(for dog: Dog) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Avatar (supports uploaded photo or icon)
                DogAvatarView(
                    photoData: dog.photoData,
                    iconName: dog.iconName,
                    avatarColor: dog.avatarColor,
                    size: 72
                )
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(dog.name)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.primary)
                        
                        Image(systemName: dog.gender == .male ? "figure.stand" : "figure.stand.dress")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(dog.gender.backgroundColor)
                            .foregroundStyle(dog.gender.tintColor)
                            .clipShape(Capsule())
                    }
                    
                    Text(dog.breed)
                        .font(.subheadline)
                        .foregroundStyle(DogTheme.textSecondary)
                    
                    HStack(spacing: 12) {
                        Label(dog.ageString, systemImage: "calendar")
                            .font(.caption)
                            .foregroundStyle(DogTheme.textSecondary)
                        
                        Label(dog.formattedWeight(for: store.preferredWeightUnit), systemImage: "scalemass")
                            .font(.caption)
                            .foregroundStyle(DogTheme.textSecondary)
                    }
                }
                Spacer()
            }
            
            // Progress Bar for Today's Routine (Habits + Medications) - Tappable Header
            Button {
                showingRoutineSummarySheet = true
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    let totalSteps = dog.todayTotalTargetSteps
                    let doneSteps = dog.todayCompletedSteps
                    
                    HStack {
                        HStack(spacing: 6) {
                            Text("Today's Healthy Routine")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(DogTheme.textSecondary)
                            
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.system(size: 13))
                                .foregroundStyle(DogTheme.primaryBlue.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        Text("\(doneSteps) of \(totalSteps) steps done")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(dog.isFullyCaredForToday && totalSteps > 0 ? DogTheme.primaryGreen : DogTheme.primaryBlue)
                    }
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(DogTheme.subtleGray)
                                .frame(height: 10)
                            
                            Capsule()
                                .fill(dog.isFullyCaredForToday && totalSteps > 0 ? AnyShapeStyle(DogTheme.primaryGreen) : AnyShapeStyle(DogTheme.greenBlueGradient))
                                .frame(width: max(0, min(geo.size.width * CGFloat(dog.todayHabitProgress), geo.size.width)), height: 10)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: dog.todayHabitProgress)
                        }
                    }
                    .frame(height: 10)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(DogTheme.softBlue.opacity(0.35))
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(DogTheme.pureWhite)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(DogTheme.primaryBlue.opacity(0.08), lineWidth: 1)
                )
        )
        .shadow(color: DogTheme.primaryBlue.opacity(0.06), radius: 10, x: 0, y: 4)
    }
    
    // MARK: - Tab Picker
    
    private var tabPicker: some View {
        HStack(spacing: 6) {
            ForEach(DetailTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 13, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.subheadline.weight(selectedTab == tab ? .bold : .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        Group {
                            if selectedTab == tab {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(DogTheme.primaryBlue)
                                    .shadow(color: DogTheme.primaryBlue.opacity(0.3), radius: 6, x: 0, y: 3)
                            } else {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(DogTheme.pureWhite)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(Color.black.opacity(0.04), lineWidth: 1)
                                    )
                            }
                        }
                    )
                    .foregroundStyle(selectedTab == tab ? .white : DogTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Habits Section
    
    private func habitsSection(for dog: Dog) -> some View {
        VStack(spacing: 14) {
            // Header & Add Habit Button
            HStack {
                Text("Daily Habits")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Button {
                    showingAddHabitSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Habit")
                    }
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(DogTheme.softTeal)
                    .foregroundStyle(DogTheme.tealAccent)
                    .clipShape(Capsule())
                }
            }
            
            if dog.dailyHabits.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "pawprint.circle")
                        .font(.system(size: 40))
                        .foregroundStyle(DogTheme.primaryGreen.opacity(0.7))
                    Text("No habits set yet")
                        .font(.headline)
                    Text("Add daily habits like morning walks, fresh water, or teeth brushing.")
                        .font(.caption)
                        .foregroundStyle(DogTheme.textSecondary)
                        .multilineTextAlignment(.center)
                    Button {
                        showingAddHabitSheet = true
                    } label: {
                        Text("+ Add First Habit")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(DogTheme.tealAccent)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(DogTheme.pureWhite)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                // If all done, show celebratory card
                if dog.isFullyCaredForToday {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title2)
                            .foregroundStyle(DogTheme.primaryGreen)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("All Done Today! 🎉")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(DogTheme.primaryGreen)
                            Text("\(dog.name) has completed their healthy habits and medications.")
                                .font(.caption)
                                .foregroundStyle(DogTheme.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(DogTheme.softGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                
                // List of habits sorted: active habits first, completed habits move to the bottom
                let habits = dog.sortedDailyHabits(for: Date())
                ForEach(habits) { habit in
                    let isCompleted = habit.isCompleted(on: Date())
                    let count = habit.completedCount(on: Date())
                    let target = habit.targetCountPerDay
                    
                    HStack(spacing: 14) {
                        // Category Icon with subtle gradient badge
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            isCompleted ? DogTheme.primaryGreen.opacity(0.18) : habit.category.color.opacity(0.18),
                                            isCompleted ? DogTheme.primaryGreen.opacity(0.08) : habit.category.color.opacity(0.06)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 46, height: 46)
                            Image(systemName: isCompleted ? "checkmark" : habit.category.iconName)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(isCompleted ? DogTheme.primaryGreen : habit.category.color)
                        }
                        
                        // Habit Info
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(habit.title)
                                    .font(.subheadline.weight(.semibold))
                                    .strikethrough(isCompleted, color: DogTheme.textSecondary)
                                    .foregroundStyle(isCompleted ? DogTheme.textSecondary : .primary)
                                
                                if isCompleted {
                                    Text("Done")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(DogTheme.primaryGreen)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(DogTheme.softGreen)
                                        .clipShape(Capsule())
                                }
                            }
                            
                            HStack(spacing: 6) {
                                // Category Pill
                                Text(habit.category.rawValue)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(habit.category.color)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(habit.category.color.opacity(0.12))
                                    .clipShape(Capsule())
                                
                                Text(habit.targetFrequency)
                                    .font(.caption2)
                                    .foregroundStyle(DogTheme.textSecondary)
                                
                                // Comment indicator button
                                Button {
                                    selectedHabitForDetail = IdentifiableUUID(id: habit.id)
                                } label: {
                                    HStack(spacing: 3) {
                                        Image(systemName: habit.comments.isEmpty ? "bubble.left" : "bubble.left.fill")
                                        if !habit.comments.isEmpty {
                                            Text("\(habit.comments.count)")
                                        }
                                    }
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(habit.comments.isEmpty ? DogTheme.textSecondary : DogTheme.purpleAccent)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(habit.comments.isEmpty ? DogTheme.subtleGray.opacity(0.6) : DogTheme.softPurple)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                            
                            if !habit.notes.isEmpty {
                                Text(habit.notes)
                                    .font(.caption2)
                                    .foregroundStyle(DogTheme.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                        
                        Spacer()
                        
                        // Checkbox / Multi-step Completion Button
                        Button {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                                store.toggleHabit(dogId: dog.id, habitId: habit.id)
                            }
                        } label: {
                            if target > 1 {
                                HStack(spacing: 4) {
                                    Image(systemName: isCompleted ? "checkmark.circle.fill" : (count > 0 ? "circle.inset.filled" : "circle"))
                                        .font(.system(size: 14, weight: .bold))
                                    Text("\(count)/\(target)")
                                        .font(.caption.weight(.bold))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(isCompleted ? DogTheme.softGreen : (count > 0 ? DogTheme.softPurple : DogTheme.subtleGray))
                                .foregroundStyle(isCompleted ? DogTheme.primaryGreen : (count > 0 ? DogTheme.purpleAccent : DogTheme.textSecondary))
                                .clipShape(Capsule())
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(isCompleted ? DogTheme.primaryGreen : Color.clear)
                                        .frame(width: 32, height: 32)
                                        .overlay(
                                            Circle()
                                                .stroke(isCompleted ? DogTheme.primaryGreen : DogTheme.subtleGray, lineWidth: 2)
                                        )
                                    
                                    if isCompleted {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(DogTheme.pureWhite)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(isCompleted ? DogTheme.primaryGreen.opacity(0.25) : Color.black.opacity(0.04), lineWidth: 1)
                            )
                    )
                    .shadow(color: Color.black.opacity(isCompleted ? 0.015 : 0.035), radius: 6, x: 0, y: 2)
                    .opacity(isCompleted ? 0.85 : 1.0)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedHabitForDetail = IdentifiableUUID(id: habit.id)
                    }
                    .contextMenu {
                        Button {
                            selectedHabitForDetail = IdentifiableUUID(id: habit.id)
                        } label: {
                            Label("View Comments & Notes", systemImage: "bubble.left.and.text.bubble.right")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive) {
                            store.deleteHabit(from: dog.id, habitId: habit.id)
                        } label: {
                            Label("Delete Habit", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Health & Weight Section
    
    private func healthSection(for dog: Dog) -> some View {
        VStack(spacing: 16) {
            // Summary Card
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Weight")
                        .font(.caption)
                        .foregroundStyle(DogTheme.textSecondary)
                    Text(dog.formattedWeight(for: store.preferredWeightUnit))
                        .font(.title2.weight(.bold))
                        .foregroundStyle(DogTheme.primaryBlue)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(DogTheme.softBlue)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Weigh-ins")
                        .font(.caption)
                        .foregroundStyle(DogTheme.textSecondary)
                    Text("\(dog.weightLogs.count)")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(DogTheme.primaryGreen)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(DogTheme.softGreen)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            
            // Weight Trend Chart (shown when 2 or more weigh-ins exist)
            if dog.weightLogs.count >= 2 {
                weightTrendChart(for: dog)
            }
            
            // Header & Log Weight Button with Unit Switcher
            HStack {
                Text("Weight History")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Picker("Unit", selection: $store.preferredWeightUnit) {
                    ForEach(WeightUnit.allCases) { u in
                        Text(u.rawValue.uppercased()).tag(u)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 86)
                
                Button {
                    showingLogWeightSheet = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle.fill")
                        Text("Log Weight")
                    }
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(DogTheme.softOrange)
                    .foregroundStyle(DogTheme.darkOrange)
                    .clipShape(Capsule())
                }
            }
            
            if dog.weightLogs.isEmpty {
                Text("No weight records logged yet.")
                    .font(.subheadline)
                    .foregroundStyle(DogTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(DogTheme.pureWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                VStack(spacing: 10) {
                    ForEach(dog.weightLogs.sorted(by: { $0.date > $1.date })) { log in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(DogTheme.softBlue)
                                    .frame(width: 40, height: 40)
                                Image(systemName: "scalemass.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(DogTheme.primaryBlue)
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(log.formatted(for: store.preferredWeightUnit))
                                    .font(.subheadline.weight(.bold))
                                if !log.notes.isEmpty {
                                    Text(log.notes)
                                        .font(.caption)
                                        .foregroundStyle(DogTheme.textSecondary)
                                }
                            }
                            
                            Spacer()
                            
                            Text(log.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption2)
                                .foregroundStyle(DogTheme.textSecondary)
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(DogTheme.pureWhite)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color.black.opacity(0.04), lineWidth: 1)
                                )
                        )
                        .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 1)
                        .contextMenu {
                            Button(role: .destructive) {
                                store.deleteWeightLog(from: dog.id, logId: log.id)
                            } label: {
                                Label("Delete Log", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Weight Trend Chart
    
    private func weightTrendChart(for dog: Dog) -> some View {
        let sortedLogs = dog.weightLogs.sorted(by: { $0.date < $1.date })
        let values = sortedLogs.map { $0.value(for: store.preferredWeightUnit) }
        let minVal = values.min() ?? 0
        let maxVal = values.max() ?? 10
        let diffSpan = maxVal - minVal
        let padding = max(0.8, diffSpan * 0.25)
        let yMin = max(0, minVal - padding)
        let yMax = maxVal + padding
        
        let firstLog = sortedLogs.first
        let lastLog = sortedLogs.last
        let totalChange = (lastLog?.value(for: store.preferredWeightUnit) ?? 0) - (firstLog?.value(for: store.preferredWeightUnit) ?? 0)
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weight Change Graph")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    if let first = firstLog, let last = lastLog {
                        Text("\(first.date.formatted(date: .abbreviated, time: .omitted)) – \(last.date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption2)
                            .foregroundStyle(DogTheme.textSecondary)
                    }
                }
                
                Spacer()
                
                // Trend badge
                HStack(spacing: 4) {
                    Image(systemName: totalChange > 0.05 ? "arrow.up.right" : (totalChange < -0.05 ? "arrow.down.right" : "equal"))
                    let sign = totalChange > 0 ? "+" : ""
                    Text("\(sign)\(String(format: "%.1f", totalChange)) \(store.preferredWeightUnit.rawValue)")
                }
                .font(.caption.weight(.bold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(abs(totalChange) < 0.1 ? DogTheme.subtleGray : (totalChange > 0 ? DogTheme.softOrange : DogTheme.softGreen))
                .foregroundStyle(abs(totalChange) < 0.1 ? DogTheme.textSecondary : (totalChange > 0 ? DogTheme.darkOrange : DogTheme.primaryGreen))
                .clipShape(Capsule())
            }
            
            Chart {
                ForEach(sortedLogs) { log in
                    AreaMark(
                        x: .value("Date", log.date, unit: .day),
                        yStart: .value("Min", yMin),
                        yEnd: .value("Weight", log.value(for: store.preferredWeightUnit))
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                DogTheme.primaryBlue.opacity(0.35),
                                DogTheme.primaryBlue.opacity(0.04)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    
                    LineMark(
                        x: .value("Date", log.date, unit: .day),
                        y: .value("Weight", log.value(for: store.preferredWeightUnit))
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(DogTheme.primaryBlue)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                    
                    PointMark(
                        x: .value("Date", log.date, unit: .day),
                        y: .value("Weight", log.value(for: store.preferredWeightUnit))
                    )
                    .foregroundStyle(DogTheme.accentOrange)
                    .symbolSize(50)
                    .annotation(position: .top, alignment: .center, spacing: 4) {
                        Text(String(format: "%.1f", log.value(for: store.preferredWeightUnit)))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(DogTheme.textSecondary)
                    }
                }
            }
            .chartYScale(domain: yMin...yMax)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))
                        .foregroundStyle(DogTheme.subtleGray)
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.caption2)
                        .foregroundStyle(DogTheme.textSecondary)
                }
            }
            .chartYAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))
                        .foregroundStyle(DogTheme.subtleGray)
                    if let doubleVal = value.as(Double.self) {
                        AxisValueLabel {
                            Text(String(format: "%.1f", doubleVal))
                                .font(.caption2)
                                .foregroundStyle(DogTheme.textSecondary)
                        }
                    }
                }
            }
            .frame(height: 180)
            .padding(.top, 6)
        }
        .padding(16)
        .background(DogTheme.pureWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.02), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Medical & Care Section
    
    private func medicalSection(for dog: Dog) -> some View {
        VStack(spacing: 20) {
            // Microchip & Allergies Card
            VStack(alignment: .leading, spacing: 12) {
                Text("Identification & Allergies")
                    .font(.headline)
                
                HStack {
                    Label("Microchip:", systemImage: "barcode.viewfinder")
                        .font(.caption)
                        .foregroundStyle(DogTheme.textSecondary)
                    Text(dog.microchipId.isEmpty ? "Not registered" : dog.microchipId)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Allergies / Sensitivities")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(DogTheme.textSecondary)
                        
                        Spacer()
                        
                        Button {
                            newAllergyName = ""
                            showingAddAllergyAlert = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Allergy")
                            }
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(DogTheme.softOrange)
                            .foregroundStyle(DogTheme.darkOrange)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    
                    if dog.allergies.isEmpty {
                        Text("No known allergies reported.")
                            .font(.caption)
                            .foregroundStyle(DogTheme.primaryGreen)
                    } else {
                        FlowLayout(spacing: 8) {
                            ForEach(dog.allergies, id: \.self) { allergy in
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.caption2)
                                    Text(allergy)
                                        .font(.caption.weight(.medium))
                                    
                                    Button {
                                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                            store.deleteAllergy(from: dog.id, allergy: allergy)
                                        }
                                    } label: {
                                        Image(systemName: "xmark")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(DogTheme.darkOrange.opacity(0.85))
                                            .padding(2)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(DogTheme.softOrange)
                                .foregroundStyle(DogTheme.darkOrange)
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(DogTheme.pureWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.black.opacity(0.04), lineWidth: 1)
                    )
            )
            .shadow(color: Color.black.opacity(0.025), radius: 6, x: 0, y: 2)
            
            // Medications
            VStack(spacing: 12) {
                HStack {
                    Text("Medications & Supplements")
                        .font(.headline)
                    Spacer()
                    Button {
                        showingAddMedSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Med")
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(DogTheme.softBlue)
                        .foregroundStyle(DogTheme.primaryBlue)
                        .clipShape(Capsule())
                    }
                }
                
                if dog.medications.isEmpty {
                    Text("No medications logged.")
                        .font(.subheadline)
                        .foregroundStyle(DogTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .background(DogTheme.pureWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                } else {
                    ForEach(dog.medications) { med in
                        let isCompleted = med.isCompleted(on: Date())
                        let count = med.completedCount(on: Date())
                        let target = med.targetCountPerDay
                        let dueStatus = med.nextDueStatus()
                        
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            !med.isActive ? DogTheme.subtleGray :
                                            isCompleted ? DogTheme.softGreen :
                                            dueStatus.isOverdue ? DogTheme.softOrange :
                                            dueStatus.isDueToday ? DogTheme.softPurple :
                                            DogTheme.softTeal
                                        )
                                        .frame(width: 40, height: 40)
                                    Image(systemName: "pills.fill")
                                        .font(.subheadline)
                                        .foregroundStyle(
                                            !med.isActive ? Color.gray :
                                            isCompleted ? DogTheme.primaryGreen :
                                            dueStatus.isOverdue ? DogTheme.accentOrange :
                                            dueStatus.isDueToday ? DogTheme.purpleAccent :
                                            DogTheme.tealAccent
                                        )
                                }
                                
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(med.name)
                                            .font(.subheadline.weight(.semibold))
                                            .strikethrough(med.isActive && isCompleted, color: DogTheme.textSecondary)
                                            .foregroundStyle(med.isActive ? (isCompleted ? DogTheme.textSecondary : .primary) : DogTheme.textSecondary)
                                        
                                        if !med.isActive {
                                            Text("Paused")
                                                .font(.system(size: 10, weight: .bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(DogTheme.subtleGray)
                                                .foregroundStyle(DogTheme.textSecondary)
                                                .clipShape(Capsule())
                                        } else if dueStatus.isOverdue && !isCompleted {
                                            Text("Overdue")
                                                .font(.system(size: 10, weight: .bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(DogTheme.softOrange)
                                                .foregroundStyle(DogTheme.darkOrange)
                                                .clipShape(Capsule())
                                        } else if dueStatus.isDueToday && !isCompleted {
                                            Text("Due")
                                                .font(.system(size: 10, weight: .bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(DogTheme.softPurple)
                                                .foregroundStyle(DogTheme.purpleAccent)
                                                .clipShape(Capsule())
                                        }
                                    }
                                    
                                    Text(med.dosage.isEmpty ? med.frequency : "\(med.dosage) • \(med.frequency)")
                                        .font(.caption)
                                        .foregroundStyle(DogTheme.textSecondary)
                                }
                                
                                Spacer()
                                
                                Button {
                                    medicationToEdit = med
                                } label: {
                                    Image(systemName: "pencil.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(DogTheme.primaryBlue.opacity(0.65))
                                }
                                .buttonStyle(.plain)
                                
                                // Active / Inactive switch
                                Toggle("", isOn: Binding(
                                    get: { med.isActive },
                                    set: { _ in store.toggleMedication(dogId: dog.id, medicationId: med.id) }
                                ))
                                .labelsHidden()
                                .tint(DogTheme.primaryGreen)
                            }
                            
                            // Last Given & Next Due Schedule Strip
                            HStack(spacing: 12) {
                                HStack(spacing: 6) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(DogTheme.primaryBlue)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("LAST GIVEN")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(DogTheme.textSecondary)
                                        Text(med.lastGivenDisplayString)
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(.primary)
                                            .lineLimit(1)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Divider()
                                    .frame(height: 24)
                                
                                HStack(spacing: 6) {
                                    Image(systemName: dueStatus.isOverdue ? "exclamationmark.circle.fill" : "calendar.badge.clock")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(
                                            !med.isActive ? DogTheme.textSecondary :
                                            dueStatus.isOverdue ? DogTheme.accentOrange :
                                            dueStatus.isDueToday ? DogTheme.purpleAccent :
                                            DogTheme.tealAccent
                                        )
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("NEXT DUE")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(DogTheme.textSecondary)
                                        Text(dueStatus.label)
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(
                                                !med.isActive ? DogTheme.textSecondary :
                                                dueStatus.isOverdue ? DogTheme.darkOrange :
                                                dueStatus.isDueToday ? DogTheme.purpleAccent :
                                                .primary
                                            )
                                            .lineLimit(1)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(DogTheme.softBlue.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            
                            // Checkoff & Routine Status Row (when active)
                            if med.isActive {
                                HStack {
                                    HStack(spacing: 6) {
                                        Image(systemName: isCompleted ? "checkmark.circle.fill" : (dueStatus.isDueToday ? "clock.fill" : "calendar"))
                                            .font(.caption)
                                            .foregroundStyle(
                                                isCompleted ? DogTheme.primaryGreen :
                                                dueStatus.isOverdue ? DogTheme.darkOrange :
                                                dueStatus.isDueToday ? DogTheme.purpleAccent :
                                                DogTheme.textSecondary
                                            )
                                        
                                        Text(
                                            isCompleted ? "Given today" :
                                            dueStatus.isOverdue ? "Overdue • In daily routine" :
                                            dueStatus.isDueToday ? "Due • In daily routine" :
                                            (med.frequency == "As Needed" ? "Give as needed" : "Not due today")
                                        )
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(
                                            isCompleted ? DogTheme.primaryGreen :
                                            dueStatus.isOverdue ? DogTheme.darkOrange :
                                            DogTheme.textSecondary
                                        )
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                            store.toggleMedicationDailyCompletion(dogId: dog.id, medicationId: med.id)
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            if target > 1 {
                                                Image(systemName: isCompleted ? "checkmark" : "plus")
                                                    .font(.system(size: 11, weight: .bold))
                                                Text("\(count)/\(target) doses")
                                                    .font(.caption.weight(.bold))
                                            } else {
                                                Image(systemName: isCompleted ? "checkmark.circle.fill" : (dueStatus.isDueToday ? "circle" : "plus.circle.fill"))
                                                    .font(.caption.weight(.bold))
                                                Text(isCompleted ? "Completed" : (dueStatus.isDueToday ? "Mark as Given" : "Log Dose"))
                                                    .font(.caption.weight(.bold))
                                            }
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(
                                            isCompleted ? DogTheme.softGreen :
                                            dueStatus.isDueToday ? DogTheme.softPurple :
                                            DogTheme.softBlue
                                        )
                                        .foregroundStyle(
                                            isCompleted ? DogTheme.primaryGreen :
                                            dueStatus.isDueToday ? DogTheme.purpleAccent :
                                            DogTheme.primaryBlue
                                        )
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(DogTheme.pureWhite)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(
                                            med.isActive && isCompleted ? DogTheme.primaryGreen.opacity(0.2) :
                                            med.isActive && dueStatus.isOverdue ? DogTheme.accentOrange.opacity(0.25) :
                                            Color.black.opacity(0.04),
                                            lineWidth: 1
                                        )
                                )
                        )
                        .shadow(color: Color.black.opacity(0.025), radius: 6, x: 0, y: 2)
                        .contextMenu {
                            Button {
                                medicationToEdit = med
                            } label: {
                                Label("Edit Schedule & Details", systemImage: "pencil")
                            }
                            
                            Button(role: .destructive) {
                                store.deleteMedication(from: dog.id, medicationId: med.id)
                            } label: {
                                Label("Delete Medication", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            
            // Vet Visits
            VStack(spacing: 12) {
                HStack {
                    Text("Vet Visits & Checkups")
                        .font(.headline)
                    Spacer()
                    Button {
                        showingLogVetSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                            Text("Log Visit")
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(DogTheme.softOrange)
                        .foregroundStyle(DogTheme.darkOrange)
                        .clipShape(Capsule())
                    }
                }
                
                if dog.vetVisits.isEmpty {
                    Text("No veterinary visits logged yet.")
                        .font(.subheadline)
                        .foregroundStyle(DogTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(18)
                        .background(DogTheme.pureWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                } else {
                    ForEach(dog.vetVisits.sorted(by: { $0.date > $1.date })) { visit in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(visit.reason)
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                Text(visit.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(DogTheme.textSecondary)
                            }
                            
                            if !visit.clinicName.isEmpty {
                                HStack(spacing: 4) {
                                    Image(systemName: "building.2.fill")
                                        .font(.caption2)
                                    Text(visit.clinicName)
                                        .font(.caption)
                                }
                                .foregroundStyle(DogTheme.primaryBlue)
                            }
                            
                            if !visit.notes.isEmpty {
                                Text(visit.notes)
                                    .font(.caption)
                                    .foregroundStyle(DogTheme.textSecondary)
                            }
                            
                            if let followUp = visit.nextDueDate {
                                HStack(spacing: 4) {
                                    Image(systemName: "bell.fill")
                                        .font(.caption2)
                                    Text("Next due: \(followUp.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.caption2.weight(.semibold))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(DogTheme.softOrange)
                                .foregroundStyle(DogTheme.darkOrange)
                                .clipShape(Capsule())
                            }
                        }
                        .padding(14)
                        .background(DogTheme.pureWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
        }
    }
    
    // MARK: - Medication Form Sheet (Add & Edit)
}

struct MedicationFormSheet: View {
    var medicationToEdit: Medication? = nil
    var onSave: (Medication) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var dosage: String
    @State private var frequency: String
    @State private var isActive: Bool
    @State private var hasLastGiven: Bool
    @State private var lastGivenDate: Date
    @State private var nextDueDate: Date
    
    private let frequencyOptions = [
        "Once Daily",
        "2x a Day",
        "3x a Day",
        "Weekly",
        "Monthly",
        "As Needed"
    ]
    
    init(medicationToEdit: Medication? = nil, onSave: @escaping (Medication) -> Void) {
        self.medicationToEdit = medicationToEdit
        self.onSave = onSave
        
        if let med = medicationToEdit {
            _name = State(initialValue: med.name)
            _dosage = State(initialValue: med.dosage)
            _frequency = State(initialValue: med.frequency)
            _isActive = State(initialValue: med.isActive)
            _hasLastGiven = State(initialValue: med.lastGivenDate != nil)
            _lastGivenDate = State(initialValue: med.lastGivenDate ?? Date())
            _nextDueDate = State(initialValue: med.nextDueDate ?? Calendar.current.startOfDay(for: Date()))
        } else {
            _name = State(initialValue: "")
            _dosage = State(initialValue: "")
            _frequency = State(initialValue: "Once Daily")
            _isActive = State(initialValue: true)
            _hasLastGiven = State(initialValue: false)
            _lastGivenDate = State(initialValue: Date())
            _nextDueDate = State(initialValue: Calendar.current.startOfDay(for: Date()))
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Medication Info") {
                    TextField("Name (e.g. Heartgard, Apoquel, Omega Oil)", text: $name)
                    TextField("Dosage (e.g. 1 tablet, 5mg, 1 pump)", text: $dosage)
                    
                    Picker("Frequency", selection: $frequency) {
                        ForEach(frequencyOptions, id: \.self) { freq in
                            Text(freq).tag(freq)
                        }
                    }
                    
                    if medicationToEdit != nil {
                        Toggle("Active", isOn: $isActive)
                            .tint(DogTheme.primaryGreen)
                    }
                }
                
                Section {
                    Toggle("Record Last Given Time", isOn: $hasLastGiven)
                        .tint(DogTheme.primaryBlue)
                    
                    if hasLastGiven {
                        DatePicker("Last Given", selection: $lastGivenDate, displayedComponents: [.date, .hourAndMinute])
                    }
                    
                    if frequency != "As Needed" {
                        DatePicker("Next Due Date", selection: $nextDueDate, displayedComponents: .date)
                    } else {
                        HStack {
                            Text("Next Due")
                            Spacer()
                            Text("As needed (not in daily routine)")
                                .font(.caption)
                                .foregroundStyle(DogTheme.textSecondary)
                        }
                    }
                } header: {
                    Text("Schedule")
                } footer: {
                    Text(frequency == "As Needed"
                         ? "As-needed medications stay in the Medical tab and aren't added to the daily routine."
                         : "This medication will only appear in Today's Healthy Routine when it is due.")
                }
            }
            .navigationTitle(medicationToEdit == nil ? "Add Medication" : "Edit Medication")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: frequency) { _, newFreq in
                if newFreq != "As Needed", hasLastGiven,
                   let calculated = Medication.calculateNextDueDate(from: lastGivenDate, frequency: newFreq) {
                    nextDueDate = calculated
                }
            }
            .onChange(of: lastGivenDate) { _, newDate in
                if frequency != "As Needed", hasLastGiven,
                   let calculated = Medication.calculateNextDueDate(from: newDate, frequency: frequency) {
                    nextDueDate = calculated
                }
            }
            .onChange(of: hasLastGiven) { _, isOn in
                if isOn, frequency != "As Needed",
                   let calculated = Medication.calculateNextDueDate(from: lastGivenDate, frequency: frequency) {
                    nextDueDate = calculated
                } else if !isOn, frequency != "As Needed" {
                    nextDueDate = Calendar.current.startOfDay(for: Date())
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(medicationToEdit == nil ? "Add" : "Save") {
                        saveMedication()
                    }
                    .font(.headline)
                    .foregroundStyle(DogTheme.tealAccent)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func saveMedication() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedDosage = dosage.trimmingCharacters(in: .whitespaces)
        let resolvedNextDue: Date? = (frequency == "As Needed") ? nil : Calendar.current.startOfDay(for: nextDueDate)
        
        if var existing = medicationToEdit {
            existing.name = trimmedName
            existing.dosage = trimmedDosage
            existing.frequency = frequency
            existing.isActive = isActive
            if hasLastGiven {
                existing.lastGivenDate = lastGivenDate
                if !existing.givenDates.contains(where: { abs($0.timeIntervalSince(lastGivenDate)) < 60 }) {
                    existing.givenDates.append(lastGivenDate)
                }
                let key = DailyHabit.dateKey(from: lastGivenDate)
                if !existing.completedDateStrings.contains(key) {
                    existing.completedDateStrings.append(key)
                }
            } else {
                existing.lastGivenDate = nil
                existing.givenDates = []
                existing.completedDateStrings = []
            }
            existing.nextDueDate = resolvedNextDue
            onSave(existing)
        } else {
            let resolvedLastGiven: Date? = hasLastGiven ? lastGivenDate : nil
            let givenDates = resolvedLastGiven.map { [$0] } ?? []
            let completedStrings = resolvedLastGiven.map { [DailyHabit.dateKey(from: $0)] } ?? []
            
            let newMed = Medication(
                name: trimmedName,
                dosage: trimmedDosage,
                frequency: frequency,
                isActive: true,
                completedDateStrings: completedStrings,
                givenDates: givenDates,
                lastGivenDate: resolvedLastGiven,
                nextDueDate: resolvedNextDue
            )
            onSave(newMed)
        }
        dismiss()
    }
}

// MARK: - Routine Summary Sheet (Interactive Checklist Popup)

struct RoutineSummarySheetView: View {
    @Bindable var store: DogStore
    var dogId: UUID
    @Environment(\.dismiss) private var dismiss
    
    private var dog: Dog? {
        store.dogs.first(where: { $0.id == dogId })
    }
    
    var body: some View {
        NavigationStack {
            if let dog = dog {
                List {
                    // Pending items ("Still To Do")
                    Section {
                        let pendingHabits = dog.dailyHabits.filter { !$0.isCompleted(on: Date()) }
                        let pendingMeds = dog.dueMedicationsForToday.filter { !$0.isCompleted(on: Date()) }
                        
                        if pendingHabits.isEmpty && pendingMeds.isEmpty {
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(DogTheme.primaryGreen)
                                Text("All habits and medications completed for today!")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(DogTheme.primaryGreen)
                            }
                            .padding(.vertical, 4)
                        } else {
                            ForEach(pendingHabits) { habit in
                                let done = habit.completedCount(on: Date())
                                let target = habit.targetCountPerDay
                                
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        store.toggleHabit(dogId: dog.id, habitId: habit.id)
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: habit.category.iconName)
                                            .font(.subheadline)
                                            .foregroundStyle(habit.category.color)
                                            .frame(width: 24)
                                        
                                        Text(habit.title)
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                        
                                        Spacer()
                                        
                                        if target > 1 {
                                            Text("\(done)/\(target)")
                                                .font(.caption2.weight(.bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(done > 0 ? DogTheme.softPurple : DogTheme.subtleGray)
                                                .foregroundStyle(done > 0 ? DogTheme.purpleAccent : DogTheme.textSecondary)
                                                .clipShape(Capsule())
                                        }
                                        
                                        Image(systemName: done > 0 ? "circle.inset.filled" : "circle")
                                            .font(.title3)
                                            .foregroundStyle(done > 0 ? DogTheme.purpleAccent : DogTheme.textSecondary.opacity(0.6))
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                            
                            ForEach(pendingMeds) { med in
                                let done = med.completedCount(on: Date())
                                let target = med.targetCountPerDay
                                
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        store.toggleMedicationDailyCompletion(dogId: dog.id, medicationId: med.id)
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "pills.fill")
                                            .font(.subheadline)
                                            .foregroundStyle(DogTheme.purpleAccent)
                                            .frame(width: 24)
                                        
                                        Text(med.name)
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                        
                                        Spacer()
                                        
                                        Text("Medication")
                                            .font(.caption2.weight(.semibold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(DogTheme.softTeal)
                                            .foregroundStyle(DogTheme.tealAccent)
                                            .clipShape(Capsule())
                                        
                                        if target > 1 {
                                            Text("\(done)/\(target)")
                                                .font(.caption2.weight(.bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(done > 0 ? DogTheme.softPurple : DogTheme.subtleGray)
                                                .foregroundStyle(done > 0 ? DogTheme.purpleAccent : DogTheme.textSecondary)
                                                .clipShape(Capsule())
                                        }
                                        
                                        Image(systemName: done > 0 ? "circle.inset.filled" : "circle")
                                            .font(.title3)
                                            .foregroundStyle(done > 0 ? DogTheme.purpleAccent : DogTheme.textSecondary.opacity(0.6))
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } header: {
                        Label("Still To Do", systemImage: "clock.badge.exclamationmark")
                            .foregroundStyle(DogTheme.coralAccent)
                    } footer: {
                        Text("Tap any item to check it off or record progress.")
                            .font(.caption2)
                            .foregroundStyle(DogTheme.textSecondary)
                    }
                    
                    // Completed items
                    Section {
                        let completedHabits = dog.dailyHabits.filter { $0.isCompleted(on: Date()) }
                        let completedMeds = dog.dueMedicationsForToday.filter { $0.isCompleted(on: Date()) }
                        
                        if completedHabits.isEmpty && completedMeds.isEmpty {
                            Text("No items completed yet today.")
                                .font(.subheadline)
                                .foregroundStyle(DogTheme.textSecondary)
                        } else {
                            ForEach(completedHabits) { habit in
                                let done = habit.completedCount(on: Date())
                                let target = habit.targetCountPerDay
                                
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        store.toggleHabit(dogId: dog.id, habitId: habit.id)
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: habit.category.iconName)
                                            .font(.subheadline)
                                            .foregroundStyle(DogTheme.primaryGreen)
                                            .frame(width: 24)
                                        
                                        Text(habit.title)
                                            .font(.body)
                                            .strikethrough(true, color: DogTheme.textSecondary)
                                            .foregroundStyle(DogTheme.textSecondary)
                                        
                                        Spacer()
                                        
                                        if target > 1 {
                                            Text("\(done)/\(target)")
                                                .font(.caption2.weight(.bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(DogTheme.softGreen)
                                                .foregroundStyle(DogTheme.primaryGreen)
                                                .clipShape(Capsule())
                                        }
                                        
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(DogTheme.primaryGreen)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                            
                            ForEach(completedMeds) { med in
                                let done = med.completedCount(on: Date())
                                let target = med.targetCountPerDay
                                
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        store.toggleMedicationDailyCompletion(dogId: dog.id, medicationId: med.id)
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "pills.fill")
                                            .font(.subheadline)
                                            .foregroundStyle(DogTheme.primaryGreen)
                                            .frame(width: 24)
                                        
                                        Text(med.name)
                                            .font(.body)
                                            .strikethrough(true, color: DogTheme.textSecondary)
                                            .foregroundStyle(DogTheme.textSecondary)
                                        
                                        Spacer()
                                        
                                        Text("Medication")
                                            .font(.caption2)
                                            .foregroundStyle(DogTheme.textSecondary)
                                        
                                        if target > 1 {
                                            Text("\(done)/\(target)")
                                                .font(.caption2.weight(.bold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(DogTheme.softGreen)
                                                .foregroundStyle(DogTheme.primaryGreen)
                                                .clipShape(Capsule())
                                        }
                                        
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(DogTheme.primaryGreen)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } header: {
                        Label("Completed", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(DogTheme.primaryGreen)
                    } footer: {
                        Text("Tap any completed item to undo or change count.")
                            .font(.caption2)
                            .foregroundStyle(DogTheme.textSecondary)
                    }
                }
            } else {
                ContentUnavailableView("Dog Not Found", systemImage: "pawprint.fill")
            }
        }
        .navigationTitle("Today's Routine Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    dismiss()
                }
                .font(.headline)
                .foregroundStyle(DogTheme.primaryBlue)
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// FlowLayout helper for chips
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        var height: CGFloat = 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var maxHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += maxHeight + spacing
                maxHeight = 0
            }
            maxHeight = max(maxHeight, size.height)
            x += size.width + spacing
        }
        height = y + maxHeight
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var maxHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += maxHeight + spacing
                maxHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            maxHeight = max(maxHeight, size.height)
            x += size.width + spacing
        }
    }
}

#Preview("Habits Tab - Bottom Completed Sorting") {
    let store = DogStore()
    if let first = store.dogs.first {
        // Mark first habit as completed to preview bottom sorting
        let _ = {
            if let habit = first.dailyHabits.first {
                store.toggleHabit(dogId: first.id, habitId: habit.id)
            }
        }()
        return NavigationStack {
            DogDetailView(store: store, dogId: first.id)
        }
    }
    return Text("No Dog")
}

#Preview("Habits Tab") {
    let store = DogStore()
    if let first = store.dogs.first {
        NavigationStack {
            DogDetailView(store: store, dogId: first.id)
        }
    }
}

#Preview("Medical Tab with Today's Meds") {
    let store = DogStore()
    if let first = store.dogs.first {
        NavigationStack {
            DogDetailView(store: store, dogId: first.id, initialTab: .medical)
        }
    }
}

#Preview("Weight History Graph") {
    let store = DogStore()
    if let first = store.dogs.first {
        NavigationStack {
            DogDetailView(store: store, dogId: first.id, initialTab: .health)
        }
    }
}

#Preview("Routine Summary Details Popup") {
    let store = DogStore()
    if let first = store.dogs.first {
        RoutineSummarySheetView(store: store, dogId: first.id)
    }
}
