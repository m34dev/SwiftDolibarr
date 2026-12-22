// Copyright 2026 M34D - William Mead
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
// 	http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

//
//  DolibarrExpenseReportLine.swift
//  SwiftDolibarr
//
//  Created by William Mead on 27/05/2025.
//

import Foundation
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
import OSLog
#endif

/// A single line item within a Dolibarr expense report.
///
/// Each line represents an individual expense with a fee type, quantity,
/// unit price, tax rate, and totals.
///
/// - Note: Requires the **Expensereport** module to be activated in Dolibarr.
/// - SeeAlso: ``DolibarrExpenseReport``
#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
@Observable
#endif
public final class DolibarrExpenseReportLine: CommonBusinessObjectLine {

    // MARK: - Properties

	/// Expense report line quantity
	///
	/// - Mapped Dolibarr property: **qty**
	public var quantity: String

	/// Expense report line unit price including tax
	///
	/// - Mapped Dolibarr property: **value_unit**
	public var unitPriceInclTax: String

	/// Expense report line date (Unix timestamp)
	///
	/// - Mapped Dolibarr property: **dates**
	public var date: Int

	/// Expense report line fee type ID
	///
	/// - Mapped Dolibarr property: **fk_c_type_fees**
	public var feeTypeId: String

	/// Expense report line fee type code
	///
	/// - Mapped Dolibarr property: **type_fees_code**
	public var feeTypeCode: String

	/// Expense report line fee type label
	///
	/// - Mapped Dolibarr property: **type_fees_libelle**
	public var feeTypeLabel: String

	/// Expense report line total amount excluding tax
	///
	/// - Mapped Dolibarr property: **total_ht**
	public var totalExclTax: String

	/// Expense report line total tax amount
	///
	/// - Mapped Dolibarr property: **total_tva**
	public var totalTax: String

	/// Expense report line total amount including tax
	///
	/// - Mapped Dolibarr property: **total_ttc**
	public var totalInclTax: String

	/// Expense report line tax rate
	///
	/// - Mapped Dolibarr property: **tva_tx**
	public var taxRate: String

	/// Expense report line comments
	public var comments: String?

	/// Expense report line project ID
	///
	/// Dolibarr leaves it out of the ``DolibarrExpenseReport/lines`` of an expense report, where only ``projectRef`` and
	/// ``projectTitle`` tell the project: `GET /expensereports/{id}/lines` (v23+) returns it.
	///
	/// - Important: Set it before updating a line. Dolibarr v23 and v24 clear the project when it is missing;
	/// later versions keep it, and clear it with `"0"`.
	///
	/// - Mapped Dolibarr property: **fk_project**
	public var projectId: String?

	/// Expense report line vehicle tax category ID, for mileage expenses
	///
	/// Set it to `"0"` to clear it.
	///
	/// - Mapped Dolibarr property: **fk_c_exp_tax_cat**
	public var vehicleCategoryId: String?

	/// ID of the file attached to the expense report line, such as a receipt, in the Dolibarr documents index
	///
	/// Set it to `"0"` to clear it.
	///
	/// - Mapped Dolibarr property: **fk_ecm_files**
	public var attachedFileId: String?

	/// Code of the tax rate, when several rates of the Dolibarr dictionary share the same percentage
	///
	/// Sent with ``taxRate``, in brackets: `"20 (CODE)"`. Without it, updating a line clears its tax code.
	///
	/// - Mapped Dolibarr property: **vat_src_code**
	public var taxCode: String?

	// Read-only, never encoded

	/// ID of the expense report the line belongs to (read-only)
	///
	/// - Mapped Dolibarr property: **fk_expensereport**
	public var expenseReportId: String?

	/// Expense report line project reference (read-only)
	///
	/// - Mapped Dolibarr property: **projet_ref**
	public var projectRef: String?

	/// Expense report line project title (read-only)
	///
	/// - Mapped Dolibarr property: **projet_title**
	public var projectTitle: String?

	/// Expense report line fee type accounting code (read-only)
	///
	/// - Mapped Dolibarr property: **type_fees_accountancy_code**
	public var feeTypeAccountingCode: String?

	/// Line local tax 1 rate percentage (read-only)
	///
	/// - Mapped Dolibarr property: **localtax1_tx**
	public var localTax1Rate: String?

	/// Line local tax 2 rate percentage (read-only)
	///
	/// - Mapped Dolibarr property: **localtax2_tx**
	public var localTax2Rate: String?

	/// Line local tax 1 type (read-only)
	///
	/// - Mapped Dolibarr property: **localtax1_type**
	public var localTax1Type: String?

	/// Line local tax 2 type (read-only)
	///
	/// - Mapped Dolibarr property: **localtax2_type**
	public var localTax2Type: String?

	/// Line total of local tax 1 (read-only)
	///
	/// - Mapped Dolibarr property: **total_localtax1**
	public var totalLocalTax1: String?

	/// Line total of local tax 2 (read-only)
	///
	/// - Mapped Dolibarr property: **total_localtax2**
	public var totalLocalTax2: String?

	/// Warning set by Dolibarr when the line exceeds an expense report rule (read-only)
	///
	/// - Mapped Dolibarr property: **rule_warning_message**
	public var ruleWarningMessage: String?

    // Computed

	/// Expense report line date
	public var dateIncurred: Date {
		Date(timeIntervalSince1970: TimeInterval(date))
	}

	/// Line tax rate as a fraction (e.g. `0.2` for 20 %)
	public var taxRateFraction: Double {
		(Double(taxRate) ?? 0) / 100
	}

	/// Line unit price including tax as a number, `0` when the value can't be parsed
	public var unitPriceInclTaxValue: Double {
		Double(unitPriceInclTax) ?? 0
	}

	/// Line unit price excluding tax, derived from the unit price including tax and the tax rate
	public var unitPriceExclTaxValue: Double {
		unitPriceInclTaxValue / (1 + taxRateFraction)
	}

	/// Line quantity as a number, `0` when the value can't be parsed
	public var quantityValue: Double {
		Double(quantity) ?? 0
	}

	/// Line total amount excluding tax as a number, `0` when the value can't be parsed
	public var totalExclTaxValue: Double {
		Double(totalExclTax) ?? 0
	}

	/// Line total amount including tax as a number, `0` when the value can't be parsed
	public var totalInclTaxValue: Double {
		Double(totalInclTax) ?? 0
	}

	/// Line local tax 1 rate percentage as a number, `nil` when it is missing or can't be parsed
	public var localTax1RateValue: Double? {
		localTax1Rate.flatMap(Double.init)
	}

	/// Line local tax 2 rate percentage as a number, `nil` when it is missing or can't be parsed
	public var localTax2RateValue: Double? {
		localTax2Rate.flatMap(Double.init)
	}

	/// Line total of local tax 1 as a number, `nil` when it is missing or can't be parsed
	public var totalLocalTax1Value: Double? {
		totalLocalTax1.flatMap(Double.init)
	}

	/// Line total of local tax 2 as a number, `nil` when it is missing or can't be parsed
	public var totalLocalTax2Value: Double? {
		totalLocalTax2.flatMap(Double.init)
	}

    // MARK: - Enums

    enum CodingKeys: String, CodingKey {
        case quantity = "qty"
        case unitPriceInclTax = "value_unit"
        case dateDecode = "dates"
        case dateEncode = "date"
        case feeTypeId = "fk_c_type_fees"
        case feeTypeCode = "type_fees_code"
        case feeTypeLabel = "type_fees_libelle"
        case totalExclTax = "total_ht"
        case totalTax = "total_tva"
        case totalInclTax = "total_ttc"
        case taxRateDecode = "tva_tx"
		case taxRateEncode = "vatrate"
        case comments
        case projectId = "fk_project"
        case vehicleCategoryId = "fk_c_exp_tax_cat"
        case attachedFileId = "fk_ecm_files"
        case taxCode = "vat_src_code"
        case expenseReportId = "fk_expensereport"
        case projectRef = "projet_ref"
        case projectTitle = "projet_title"
        case feeTypeAccountingCode = "type_fees_accountancy_code"
        case localTax1Rate = "localtax1_tx"
        case localTax2Rate = "localtax2_tx"
        case localTax1Type = "localtax1_type"
        case localTax2Type = "localtax2_type"
        case totalLocalTax1 = "total_localtax1"
        case totalLocalTax2 = "total_localtax2"
        case ruleWarningMessage = "rule_warning_message"
    }

    // MARK: - Inits

    public init(
        quantity: String,
        unitPriceInclTax: String,
        date: Int,
        feeTypeId: String,
        feeTypeCode: String,
        feeTypeLabel: String,
        totalExclTax: String,
        totalTax: String,
        totalInclTax: String,
        taxRate: String,
        comments: String? = nil,
        id: String = "",
        rang: String = "",
        arrayOptions: [String: MultiType]? = nil,
        projectId: String? = nil,
        vehicleCategoryId: String? = nil,
        attachedFileId: String? = nil,
        taxCode: String? = nil,
        expenseReportId: String? = nil,
        projectRef: String? = nil,
        projectTitle: String? = nil,
        feeTypeAccountingCode: String? = nil,
        localTax1Rate: String? = nil,
        localTax2Rate: String? = nil,
        localTax1Type: String? = nil,
        localTax2Type: String? = nil,
        totalLocalTax1: String? = nil,
        totalLocalTax2: String? = nil,
        ruleWarningMessage: String? = nil
    ) {
        self.quantity = quantity
        self.unitPriceInclTax = unitPriceInclTax
        self.date = date
        self.feeTypeId = feeTypeId
        self.feeTypeCode = feeTypeCode
        self.feeTypeLabel = feeTypeLabel
        self.totalExclTax = totalExclTax
        self.totalTax = totalTax
        self.totalInclTax = totalInclTax
        self.taxRate = taxRate
        self.comments = comments
        self.projectId = projectId
        self.vehicleCategoryId = vehicleCategoryId
        self.attachedFileId = attachedFileId
        self.taxCode = taxCode
        self.expenseReportId = expenseReportId
        self.projectRef = projectRef
        self.projectTitle = projectTitle
        self.feeTypeAccountingCode = feeTypeAccountingCode
        self.localTax1Rate = localTax1Rate
        self.localTax2Rate = localTax2Rate
        self.localTax1Type = localTax1Type
        self.localTax2Type = localTax2Type
        self.totalLocalTax1 = totalLocalTax1
        self.totalLocalTax2 = totalLocalTax2
        self.ruleWarningMessage = ruleWarningMessage
        super.init(id: id, rang: rang, arrayOptions: arrayOptions)
    }

	required public init(from decoder: any Decoder) throws {
        do {
            #if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
            Logger.logWithoutSignal("\(Self.self).init.decode", level: .info, category: .api)
            #endif
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.quantity = try container.decode(String.self, forKey: .quantity)
            self.unitPriceInclTax = try container.decode(String.self, forKey: .unitPriceInclTax)
            self.date = try container.decode(Int.self, forKey: .dateDecode)
            self.feeTypeId = try container.decode(String.self, forKey: .feeTypeId)
            self.feeTypeCode = try container.decode(String.self, forKey: .feeTypeCode)
            // `null` when the fee type was deleted from the Dolibarr dictionary
            self.feeTypeLabel = try container.decodeIfPresent(String.self, forKey: .feeTypeLabel) ?? ""
            self.totalExclTax = try container.decode(String.self, forKey: .totalExclTax)
            self.totalTax = try container.decode(String.self, forKey: .totalTax)
            self.totalInclTax = try container.decode(String.self, forKey: .totalInclTax)
            self.taxRate = try container.decode(String.self, forKey: .taxRateDecode)
            self.comments = try container.decodeIfPresent(String.self, forKey: .comments)
            self.projectId = try container.decodeIdIfPresent(forKey: .projectId)
            self.vehicleCategoryId = try container.decodeIdIfPresent(forKey: .vehicleCategoryId)
            self.attachedFileId = try container.decodeIdIfPresent(forKey: .attachedFileId)
            self.taxCode = try container.decodeNonEmptyStringIfPresent(forKey: .taxCode)
            self.expenseReportId = try container.decodeIdIfPresent(forKey: .expenseReportId)
            self.projectRef = try container.decodeNonEmptyStringIfPresent(forKey: .projectRef)
            self.projectTitle = try container.decodeNonEmptyStringIfPresent(forKey: .projectTitle)
            self.feeTypeAccountingCode = try container.decodeNonEmptyStringIfPresent(forKey: .feeTypeAccountingCode)
            self.localTax1Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Rate)
            self.localTax2Rate = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Rate)
            self.localTax1Type = try container.decodeNonEmptyStringIfPresent(forKey: .localTax1Type)
            self.localTax2Type = try container.decodeNonEmptyStringIfPresent(forKey: .localTax2Type)
            self.totalLocalTax1 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax1)
            self.totalLocalTax2 = try container.decodeNonEmptyStringIfPresent(forKey: .totalLocalTax2)
            self.ruleWarningMessage = try container.decodeNonEmptyStringIfPresent(forKey: .ruleWarningMessage)
            try super.init(from: decoder)
            #if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
            Logger.logWithoutSignal("\(Self.self).init.decoded", level: .info, category: .api)
            #endif
        } catch let error as DecodingError {
			#if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
			Logger.logDecodingError(error, decodeContext: "\(Self.self).init")
			#endif
            throw error
        } catch {
            #if os(iOS) || os(macOS) || os(watchOS) || os(tvOS) || os(visionOS)
            Logger.logErrorWithSignal(error, context: "\(Self.self).init", category: .api)
            #endif
            throw error
        }
    }

    public init(copying source: DolibarrExpenseReportLine) {
        self.quantity = source.quantity
        self.unitPriceInclTax = source.unitPriceInclTax
        self.date = source.date
        self.feeTypeId = source.feeTypeId
        self.feeTypeCode = source.feeTypeCode
        self.feeTypeLabel = source.feeTypeLabel
        self.totalExclTax = source.totalExclTax
        self.totalTax = source.totalTax
        self.totalInclTax = source.totalInclTax
        self.taxRate = source.taxRate
        self.comments = source.comments
        self.projectId = source.projectId
        self.vehicleCategoryId = source.vehicleCategoryId
        self.attachedFileId = source.attachedFileId
        self.taxCode = source.taxCode
        self.expenseReportId = source.expenseReportId
        self.projectRef = source.projectRef
        self.projectTitle = source.projectTitle
        self.feeTypeAccountingCode = source.feeTypeAccountingCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.localTax1Type = source.localTax1Type
        self.localTax2Type = source.localTax2Type
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.ruleWarningMessage = source.ruleWarningMessage
        super.init(copying: source)
    }

    // MARK: - Methods

    public func copy(_ source: DolibarrExpenseReportLine) {
        self.quantity = source.quantity
        self.unitPriceInclTax = source.unitPriceInclTax
        self.date = source.date
        self.feeTypeId = source.feeTypeId
        self.feeTypeCode = source.feeTypeCode
        self.feeTypeLabel = source.feeTypeLabel
        self.totalExclTax = source.totalExclTax
        self.totalTax = source.totalTax
        self.totalInclTax = source.totalInclTax
        self.taxRate = source.taxRate
        self.comments = source.comments
        self.projectId = source.projectId
        self.vehicleCategoryId = source.vehicleCategoryId
        self.attachedFileId = source.attachedFileId
        self.taxCode = source.taxCode
        self.expenseReportId = source.expenseReportId
        self.projectRef = source.projectRef
        self.projectTitle = source.projectTitle
        self.feeTypeAccountingCode = source.feeTypeAccountingCode
        self.localTax1Rate = source.localTax1Rate
        self.localTax2Rate = source.localTax2Rate
        self.localTax1Type = source.localTax1Type
        self.localTax2Type = source.localTax2Type
        self.totalLocalTax1 = source.totalLocalTax1
        self.totalLocalTax2 = source.totalLocalTax2
        self.ruleWarningMessage = source.ruleWarningMessage
        super.copy(source)
    }

    // MARK: - Protocol methods

	override public func hash(into hasher: inout Hasher) {
        hasher.combine(quantity)
		hasher.combine(unitPriceInclTax)
        hasher.combine(date)
		hasher.combine(feeTypeId)
		hasher.combine(feeTypeCode)
		hasher.combine(feeTypeLabel)
		hasher.combine(totalExclTax)
		hasher.combine(totalTax)
		hasher.combine(totalInclTax)
		hasher.combine(taxRate)
        hasher.combine(optional: comments)
		hasher.combine(optional: projectId)
		hasher.combine(optional: vehicleCategoryId)
		hasher.combine(optional: attachedFileId)
		hasher.combine(optional: taxCode)
		hasher.combine(optional: expenseReportId)
		hasher.combine(optional: projectRef)
		hasher.combine(optional: projectTitle)
		hasher.combine(optional: feeTypeAccountingCode)
		hasher.combine(optional: localTax1Rate)
		hasher.combine(optional: localTax2Rate)
		hasher.combine(optional: localTax1Type)
		hasher.combine(optional: localTax2Type)
		hasher.combine(optional: totalLocalTax1)
		hasher.combine(optional: totalLocalTax2)
		hasher.combine(optional: ruleWarningMessage)
        super.hash(into: &hasher)
    }

	override public func isEqual(to other: CommonBusinessObjectLine) -> Bool {
		guard let other = other as? DolibarrExpenseReportLine else { return false }
		return quantity == other.quantity
		&& unitPriceInclTax == other.unitPriceInclTax
		&& date == other.date
		&& feeTypeId == other.feeTypeId
		&& feeTypeCode == other.feeTypeCode
		&& feeTypeLabel == other.feeTypeLabel
		&& totalExclTax == other.totalExclTax
		&& totalTax == other.totalTax
		&& totalInclTax == other.totalInclTax
		&& taxRate == other.taxRate
		&& comments == other.comments
		&& projectId == other.projectId
		&& vehicleCategoryId == other.vehicleCategoryId
		&& attachedFileId == other.attachedFileId
		&& taxCode == other.taxCode
		&& expenseReportId == other.expenseReportId
		&& projectRef == other.projectRef
		&& projectTitle == other.projectTitle
		&& feeTypeAccountingCode == other.feeTypeAccountingCode
		&& localTax1Rate == other.localTax1Rate
		&& localTax2Rate == other.localTax2Rate
		&& localTax1Type == other.localTax1Type
		&& localTax2Type == other.localTax2Type
		&& totalLocalTax1 == other.totalLocalTax1
		&& totalLocalTax2 == other.totalLocalTax2
		&& ruleWarningMessage == other.ruleWarningMessage
		&& super.isEqual(to: other)
	}

	override public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(quantity, forKey: .quantity)
		try container.encode(unitPriceInclTax, forKey: .unitPriceInclTax)
		try container.encode(date, forKey: .dateEncode)
		try container.encode(feeTypeId, forKey: .feeTypeId)
		try container.encode(feeTypeCode, forKey: .feeTypeCode)
		try container.encode(feeTypeLabel, forKey: .feeTypeLabel)
		try container.encode(totalExclTax, forKey: .totalExclTax)
		try container.encode(totalTax, forKey: .totalTax)
		try container.encode(totalInclTax, forKey: .totalInclTax)
		try container.encode(taxRateWithCode, forKey: .taxRateEncode)
		try container.encodeIfPresent(comments, forKey: .comments)
		try container.encodeIfPresentAndNotEmpty(projectId, forKey: .projectId)
		try container.encodeIfPresentAndNotEmpty(vehicleCategoryId, forKey: .vehicleCategoryId)
		try container.encodeIfPresentAndNotEmpty(attachedFileId, forKey: .attachedFileId)
        try super.encode(to: encoder)
    }

	/// Tax rate followed by its code in brackets, the only form in which Dolibarr reads the code of a line
	private var taxRateWithCode: String {
		guard let taxCode, !taxCode.isEmpty, !taxRate.contains("(") else { return taxRate }
		return "\(taxRate) (\(taxCode))"
	}

	static public func == (lhs: DolibarrExpenseReportLine, rhs: DolibarrExpenseReportLine) -> Bool {
		lhs.quantity == rhs.quantity &&
		lhs.unitPriceInclTax == rhs.unitPriceInclTax &&
		lhs.date == rhs.date &&
		lhs.feeTypeId == rhs.feeTypeId &&
		lhs.feeTypeCode == rhs.feeTypeCode &&
		lhs.feeTypeLabel == rhs.feeTypeLabel &&
		lhs.totalExclTax == rhs.totalExclTax &&
		lhs.totalTax == rhs.totalTax &&
		lhs.totalInclTax == rhs.totalInclTax &&
		lhs.taxRate == rhs.taxRate &&
		lhs.comments == rhs.comments &&
		(lhs as CommonBusinessObjectLine) == (rhs as CommonBusinessObjectLine)
	}

}
