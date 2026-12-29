//
//  CalculatorTests.swift
//  Tibia MoreTests
//

import XCTest
@testable import Tibia_More

/// The expected numbers were checked against tibiacalculator.com in December 2026, except where a comment says otherwise.
final class CalculatorTests: XCTestCase {

    // MARK: - Exercise weapons

    func testExerciseWeaponsForMagic() {
        XCTAssertEqual(weapons(.druid, .magic, 130, 131), 1_283)
        XCTAssertEqual(weapons(.paladin, .magic, 35, 36), 695)
        XCTAssertEqual(weapons(.monk, .magic, 40, 41), 41)
        XCTAssertEqual(weapons(.knight, .magic, 10, 12), 1_260) // The site says 1, which can't be right
    }

    /// The site uses the same speed for every skill, which gives about 0.4% less. These follow the wiki's number for each skill.
    func testExerciseWeaponsForOtherSkills() {
        XCTAssertEqual(weapons(.knight, .melee, 10, 60), 17)
        XCTAssertEqual(weapons(.knight, .melee, 100, 110), 1_177)
        XCTAssertEqual(weapons(.knight, .melee, 140, 141), 3_340)
        XCTAssertEqual(weapons(.paladin, .distance, 140, 141), 3_340)
        XCTAssertEqual(weapons(.knight, .shielding, 140, 141), 3_340)
        XCTAssertEqual(weapons(.monk, .fist, 140, 141), 3_340)
    }

    func testExerciseWeaponBonuses() {
        let goal = SkillGoal(vocation: .knight, skill: .melee, from: 100, to: 110)
        XCTAssertEqual(ExerciseTraining(goal: goal, weapon: .durable, hasPrivateDummy: true)?.weapons, 297)

        let loyalGoal = SkillGoal(vocation: .knight, skill: .melee, from: 100, to: 110, loyaltyPercent: 25)
        let training = ExerciseTraining(goal: loyalGoal, weapon: .lasting, hasPrivateDummy: true, isDoubleEvent: true)
        XCTAssertEqual(training?.weapons, 15)
        XCTAssertEqual(training?.gold, 187_500_000)
        XCTAssertEqual(training?.storeCoins, 10_800)
    }

    func testExerciseTimeIsTwoSecondsPerCharge() throws {
        let goal = SkillGoal(vocation: .knight, skill: .melee, from: 10, to: 11)
        let training = try XCTUnwrap(ExerciseTraining(goal: goal, weapon: .regular))

        XCTAssertEqual(training.charges, 7) // 50 points, 7.2 for each charge
        XCTAssertEqual(training.seconds, 14)
        XCTAssertEqual(training.weapons, 1)
        XCTAssertEqual(training.gold, 434_028)
        XCTAssertEqual(training.storeCoins, 25)
    }

    /// A number too big for an `Int` would crash the app.
    func testGoalsOutOfReach() {
        let goal = SkillGoal(vocation: .knight, skill: .magic, from: 10, to: 150)

        XCTAssertNil(ExerciseTraining(goal: goal, weapon: .regular))
        XCTAssertNil(OfflineTraining(goal: goal))
    }

    func testEveryVocationAndSkillAtTheLimits() {
        for vocation in Vocation.allCases {
            for skill in Skill.allCases {
                let first = SkillGoal(vocation: vocation, skill: skill, from: skill.lowestLevel, to: skill.lowestLevel + 1)
                XCTAssertNotNil(ExerciseTraining(goal: first, weapon: .regular))
                XCTAssertNotNil(OfflineTraining(goal: first))

                let whole = SkillGoal(vocation: vocation, skill: skill, from: skill.lowestLevel, to: 1_000)
                _ = ExerciseTraining(goal: whole, weapon: .lasting)
                _ = OfflineTraining(goal: whole)
            }
        }
    }

    // MARK: - Skill points

    func testGoalAlreadyReached() {
        XCTAssertEqual(SkillGoal(vocation: .knight, skill: .melee, from: 100, to: 100).points, 0)
        XCTAssertEqual(SkillGoal(vocation: .knight, skill: .melee, from: 100, to: 90).points, 0)
        XCTAssertEqual(SkillGoal(vocation: .knight, skill: .melee, from: 5, to: 90).points, 0) // Skills start at 10
    }

    func testPercentDone() {
        XCTAssertEqual(SkillGoal(vocation: .knight, skill: .melee, from: 10, to: 11, percentDone: 50).points, 25)
        XCTAssertEqual(SkillGoal(vocation: .knight, skill: .melee, from: 10, to: 11, percentDone: 100).points, 0)
        XCTAssertEqual(SkillGoal(vocation: .knight, skill: .melee, from: 10, to: 11, percentDone: 150).points, 0)
    }

    // MARK: - Offline training

    func testOfflineTraining() throws {
        XCTAssertEqual(try offlineHours(.knight, .melee, 100, 105, percentDone: 50), 1_654, accuracy: 1)
        XCTAssertEqual(try offlineHours(.knight, .melee, 101, 105), 1_507, accuracy: 1)
        XCTAssertEqual(try offlineHours(.knight, .melee, 101, 105, loyaltyPercent: 10), 1_370, accuracy: 1)
        XCTAssertEqual(try offlineHours(.knight, .melee, 101, 105, isDoubleEvent: true), 753, accuracy: 1)
        XCTAssertEqual(try offlineHours(.monk, .fist, 101, 105), 1_507, accuracy: 1)
        XCTAssertEqual(try offlineHours(.paladin, .distance, 101, 105), 1_130, accuracy: 1)
        XCTAssertEqual(try offlineHours(.druid, .magic, 81, 85), 9_295, accuracy: 1)
    }

    func testOfflineNightsAreRoundedUp() throws {
        let goal = SkillGoal(vocation: .knight, skill: .melee, from: 101, to: 105)
        XCTAssertEqual(try XCTUnwrap(OfflineTraining(goal: goal)).nights, 126) // 1,507 hours, 12 for each night

        let shortGoal = SkillGoal(vocation: .knight, skill: .melee, from: 10, to: 11)
        XCTAssertEqual(try XCTUnwrap(OfflineTraining(goal: shortGoal)).nights, 1)
    }

    // MARK: - Experience

    func testExperience() {
        XCTAssertEqual(Experience.total(atLevel: 1), 0)
        XCTAssertEqual(Experience.total(atLevel: 8), 4_200)
        XCTAssertEqual(Experience.needed(from: 100, to: 120), 11_699_000)
        XCTAssertEqual(Experience.needed(from: 1_808, to: 2_000), 34_758_505_600)
        XCTAssertEqual(Experience.needed(from: 120, to: 100), 0)
    }

    func testHuntingTime() {
        XCTAssertEqual(Experience.hours(for: 15_000_000, perHour: 5_000_000), 3)
        XCTAssertNil(Experience.hours(for: 15_000_000, perHour: 0))
    }

    /// The site allows one level more at the top, 151 for level 100. By the wiki's rule that is less than two thirds.
    func testSharingRange() {
        XCTAssertEqual(Experience.sharingRange(forLevel: 100), 67...150)
        XCTAssertEqual(Experience.sharingRange(forLevel: 1_808), 1_206...2_712)
        XCTAssertEqual(Experience.sharingRange(forLevel: 1), 1...1)

        for level in 1...3_000 {
            let range = Experience.sharingRange(forLevel: level)
            XCTAssertTrue(range.contains(level))
            XCTAssertTrue(range.lowerBound * 3 >= level * 2 && (range.lowerBound - 1) * 3 < level * 2)
            XCTAssertTrue(level * 3 >= range.upperBound * 2 && level * 3 < (range.upperBound + 1) * 2)
        }
    }

    // MARK: - Tibia Coins

    func testTibiaCoins() {
        let coins = TibiaCoins(price: 39_800)

        XCTAssertEqual(coins.gold(forCoins: 250), 9_950_000)
        XCTAssertEqual(coins.coins(forGold: 10_000_000).coins, 251)
        XCTAssertEqual(coins.coins(forGold: 10_000_000).goldLeft, 10_200)
        XCTAssertEqual(TibiaCoins(price: 0).coins(forGold: 100).coins, 0)
    }

    // MARK: - Screens

    func testTargetLevelStaysAboveTheLevel() {
        let viewModel = ExperienceCalculatorViewModel()

        viewModel.level = viewModel.target + 10
        XCTAssertEqual(viewModel.target, viewModel.level + 1)
        XCTAssertTrue(viewModel.targetRange.contains(viewModel.target))

        viewModel.level = viewModel.levelRange.upperBound
        XCTAssertEqual(viewModel.target, viewModel.targetRange.upperBound)
    }

    func testFinishDateCountsToday() throws {
        let viewModel = ExperienceCalculatorViewModel()
        let calendar = Calendar.current
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 28)))

        XCTAssertEqual(viewModel.days, 13) // Level 250 to 300, 5 kk an hour, 3 hours a day
        XCTAssertEqual(viewModel.finishDate(from: today), calendar.date(from: DateComponents(year: 2027, month: 1, day: 9)))

        viewModel.level = 1
        viewModel.target = viewModel.targetRange.upperBound
        viewModel.experiencePerHour = viewModel.experiencePerHourRange.lowerBound
        viewModel.hoursPerDay = 1
        XCTAssertNil(viewModel.finishDate(from: today))
    }

    func testSwappingCoinsAndGold() {
        let savedPrice = DefaultStorage.shared.retrieveInt(key: .coinPrice)
        defer {
            if let savedPrice {
                DefaultStorage.shared.save(key: .coinPrice, value: savedPrice)
            } else {
                DefaultStorage.shared.clear(key: .coinPrice)
            }
        }

        let viewModel = CoinsCalculatorViewModel()
        viewModel.price = 39_800
        XCTAssertEqual(CoinsCalculatorViewModel().price, 39_800) // Remembered

        viewModel.amount = 250
        XCTAssertEqual(viewModel.result, 9_950_000)

        viewModel.swap()
        XCTAssertEqual(viewModel.amount, 9_950_000)
        XCTAssertEqual(viewModel.result, 250)
        XCTAssertEqual(viewModel.goldLeft, 0)

        viewModel.price = viewModel.priceRange.lowerBound
        viewModel.amount = viewModel.amountRange.upperBound
        viewModel.swap()
        XCTAssertEqual(viewModel.amount, viewModel.amountRange.upperBound)
    }

    func testStartingFromACharacter() {
        let viewModel = ExperienceCalculatorViewModel(level: 1_808)
        XCTAssertEqual(viewModel.level, 1_808)
        XCTAssertEqual(viewModel.target, 1_809)

        XCTAssertEqual(ExperienceCalculatorViewModel(level: 0).level, 250)
    }

    func testCharacterThatLoadsAfterTheCalculatorOpens() {
        let viewModel = ExperienceCalculatorViewModel()
        viewModel.start(at: 684)
        XCTAssertEqual(viewModel.level, 684)
        XCTAssertEqual(viewModel.target, 685)

        viewModel.target = 700
        viewModel.start(at: 690)
        XCTAssertEqual(viewModel.level, 684)
        XCTAssertEqual(viewModel.target, 700)
    }

    // MARK: - Training choices

    func testEachVocationAndSkillHasItsOwnGoal() {
        var choices = TrainingChoices(vocation: .knight)
        choices[.melee].from = 118
        choices[.melee].percentDone = 35
        XCTAssertEqual(choices[.melee].to, 119) // Always above the current skill
        XCTAssertEqual(choices[.shielding].from, 100)

        choices.vocation = .monk
        XCTAssertEqual(choices[.fist].from, 100)

        choices.vocation = .knight
        choices.loyaltyPercent = 20
        XCTAssertEqual(choices[.melee].from, 118)
        XCTAssertEqual(choices[.melee].percentDone, 35)
        XCTAssertEqual(choices[.melee].loyaltyPercent, 20)
    }

    func testSkillThatACalculatorDoesNotHave() {
        var choices = TrainingChoices(vocation: .knight)
        choices.skill = .magic
        XCTAssertEqual(choices.skill(in: Vocation.knight.exerciseSkills), .magic)
        XCTAssertEqual(choices.skill(in: Vocation.knight.offlineSkills), .melee)

        choices.vocation = .paladin
        choices.skill = .melee
        XCTAssertEqual(choices.skill(in: Vocation.paladin.exerciseSkills), .distance)
    }

    func testTrainingChoicesAreRemembered() {
        let saved: TrainingChoices? = DefaultStorage.shared.retrieveModel(key: .trainingChoices)
        defer {
            DefaultStorage.shared.clear(key: .trainingChoices)
            saved?.save()
        }

        DefaultStorage.shared.clear(key: .trainingChoices)
        XCTAssertEqual(ExerciseCalculatorViewModel(vocation: .druid).choices.vocation, .druid)

        // The character can load after the calculator opens
        let viewModel = ExerciseCalculatorViewModel()
        viewModel.isDoubleEvent = true
        viewModel.start(with: .monk)
        XCTAssertEqual(viewModel.choices.vocation, .monk)
        XCTAssertTrue(viewModel.isDoubleEvent)
        XCTAssertFalse(TrainingChoices.areSaved)

        viewModel.choices.vocation = .paladin
        viewModel.choices[.distance].from = 121
        viewModel.choices.weapon = .lasting
        viewModel.start(with: .druid)
        XCTAssertEqual(viewModel.choices.vocation, .paladin)

        // The other calculator starts with the same skill, and the character's vocation doesn't replace the choice.
        let offline = OfflineCalculatorViewModel(vocation: .druid)
        XCTAssertEqual(offline.choices.vocation, .paladin)
        XCTAssertEqual(offline.choices[.distance].from, 121)
        XCTAssertEqual(ExerciseCalculatorViewModel().choices.weapon, .lasting)
    }

    func testDefaultGoalsAreInReach() {
        for vocation in Vocation.allCases {
            let choices = TrainingChoices(vocation: vocation)

            for skill in vocation.exerciseSkills {
                XCTAssertNotNil(ExerciseTraining(goal: choices[skill], weapon: .regular), "\(vocation) \(skill)")
            }

            for skill in vocation.offlineSkills {
                XCTAssertNotNil(OfflineTraining(goal: choices[skill]), "\(vocation) \(skill)")
            }
        }
    }

    // MARK: - Numbers

    /// The separators depend on the region, so this only looks at the unit and at numbers without them.
    func testShortNumbers() {
        XCTAssertEqual(1_808.formattedNumber, "1808")
        XCTAssertEqual(999.formattedKK, "999")
        XCTAssertEqual(250_000.formattedKK, "250\u{00A0}k")
        XCTAssertEqual(5_000_000.formattedKK, "5\u{00A0}kk")
    }

    func testCalculatorsStartWithTheChosenCharacter() {
        let names = ["Kharsek", "Mira Dawnleaf"]
        
        XCTAssertEqual(CalculatorsViewModel.selection(saved: nil, in: names), "Kharsek")
        XCTAssertEqual(CalculatorsViewModel.selection(saved: "Mira Dawnleaf", in: names), "Mira Dawnleaf")
        XCTAssertEqual(CalculatorsViewModel.selection(saved: "Old Tobren", in: names), "Kharsek")
        XCTAssertNil(CalculatorsViewModel.selection(saved: "Kharsek", in: []))
    }
    
    // MARK: - Helpers

    private func weapons(_ vocation: Vocation, _ skill: Skill, _ from: Int, _ to: Int) -> Int? {
        return ExerciseTraining(goal: SkillGoal(vocation: vocation, skill: skill, from: from, to: to), weapon: .regular)?.weapons
    }

    private func offlineHours(_ vocation: Vocation,
                              _ skill: Skill,
                              _ from: Int,
                              _ to: Int,
                              percentDone: Double = 0,
                              loyaltyPercent: Double = 0,
                              isDoubleEvent: Bool = false) throws -> Double {
        let goal = SkillGoal(vocation: vocation,
                             skill: skill,
                             from: from,
                             to: to,
                             percentDone: percentDone,
                             loyaltyPercent: loyaltyPercent)
        return try XCTUnwrap(OfflineTraining(goal: goal, isDoubleEvent: isDoubleEvent)).hours
    }
    
}
