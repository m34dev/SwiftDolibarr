# Swift Dolibarr Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org) using the following scheme: MAJOR.MINOR.PATCH

## [Unreleased]

### Added
- External reference `refExt` (`ref_ext`) on `DolibarrInvoice`, saved on create and update
- Missing fields on `DolibarrInvoice`: payment due date `dueDate` (`date_lim_reglement`), with `dateDue`, bank account `bankAccountId` (`fk_account`), source invoice of a replacement invoice or credit note `sourceInvoiceId` (`fk_facture_source`) and PDF model `pdfModel` (`model_pdf`). The due date is only sent on creation, where Dolibarr computes it from the payment terms when it isn't set: on update, Dolibarr v20+ computes it again from the payment terms, which the body always sends, depending on the order of the keys, which `JSONEncoder` doesn't keep
- Point of sale fields on `DolibarrInvoice`, for invoices made with TakePOS or CashDesk, named as on `DolibarrOrder`: `moduleSource` (`module_source`), `posSource` (`pos_source`), the read-only receipt print count `posPrintCount` (`pos_print_counter`, Dolibarr v23+), and `isPointOfSale`. An empty module or terminal decodes as `nil`
- Missing supplier invoice fields on `DolibarrSupplierInvoice`, from the Dolibarr `FactureFournisseur` object:
  - External reference `refExt` (`ref_ext`) and VAT reverse charge `vatReverseCharge` (`vat_reverse_charge`), with `isVatReverseCharge`, saved on create and update
  - PDF model `pdfModel` (`model_pdf`), only saved on update: `POST /supplierinvoices` ignores it
  - Incoterms `incotermsId` (`fk_incoterms`) and `incotermsLocation` (`location_incoterms`), and exchange rate `multicurrencyRate` (`multicurrency_tx`), with `multicurrencyRateValue`, only saved on creation: `PUT /supplierinvoices/{id}` ignores them. Dolibarr uses the currency's current rate when it is not sent
  - Read-only, never encoded: the codes `paymentMethodCode` (`mode_reglement_code`) and `paymentTermsCode` (`cond_reglement_code`), incoterms label `incotermsLabel` (`label_incoterms`), `totalLocalTax1` (`total_localtax1`) and `totalLocalTax2` (`total_localtax2`), and totals in the invoice currency `multicurrencyTotalExclTax` (`multicurrency_total_ht`), `multicurrencyTotalTax` (`multicurrency_total_tva`) and `multicurrencyTotalInclTax` (`multicurrency_total_ttc`), with their `Value` numbers and those of the local tax totals
- More supplier invoice fields on `DolibarrSupplierInvoice`:
  - Subtype `subtypeId` (`subtype`, v19+) and tax point date `pointOfTaxDate` (`date_pointoftax`, v23+), with `datePointOfTax`, saved on create and update
  - Payment reference `paymentReference` (`payment_reference`, v25+), only saved on update, and template invoice `templateInvoiceId` (`fk_fac_rec_source`), only saved on creation
  - Read-only, never encoded: transport mode `transportModeId` (`transport_mode_id`), and credit notes `creditNoteIds` (`creditnote_ids`, v22+), only returned by `GET /supplierinvoices/{id}`
- Read-only fixed discount `discountId` (`fk_remise_except`) and parent line `parentLineId` (`fk_parent_line`) on `DolibarrSupplierInvoiceLine`, and `arrayOptions` in its initialiser
- More quote fields on `DolibarrQuote`, from the Dolibarr `Propal` object:
  - External reference `refExt` (`ref_ext`) and deposit percentage `depositPercent` (`deposit_percent`), with `depositPercentValue`, saved on create and update
  - Bank account `bankAccountId` (`fk_account`), default warehouse `warehouseId` (`warehouse_id`), incoterms `incotermsId` (`fk_incoterms`) and `incotermsLocation` (`location_incoterms`), and exchange rate `multicurrencyRate` (`multicurrency_tx`), with `multicurrencyRateValue`. Dolibarr only saves them when creating the quote: `PUT /proposals/{id}` ignores them
  - Read-only: signature date `dateSignature` (`date_signature`), with `dateSigned`, closing date `dateClose` (`date_cloture`, v23+), with `dateClosed`, closing user `userCloseId` (`user_closing_id`), incoterms label `incotermsLabel` (`label_incoterms`), totals in the quote currency `multicurrencyTotalExclTax` (`multicurrency_total_ht`), `multicurrencyTotalTax` (`multicurrency_total_tva`) and `multicurrencyTotalInclTax` (`multicurrency_total_ttc`), with their `Value` numbers, and internal contacts `internalContactIds` (`contacts_ids_internal`)
- Missing customer order fields on `DolibarrOrder`, from the Dolibarr `Commande` object:
  - External reference `refExt` (`ref_ext`), input method `orderMethodId` (`source`, a `DolibarrOrderingMethod` ID, only saved when creating), `depositPercent` (`deposit_percent`), with `depositPercentValue`, and default bank account `bankAccountId` (`fk_account`)
  - Delivery details: default warehouse `warehouseId` (`warehouse_id`), `deliveryAddressId` (`fk_delivery_address`), and incoterms `incotermsId` (`fk_incoterms`) and `incotermsLocation` (`location_incoterms`). Dolibarr only saves the delivery address and incoterms when creating the order
  - Point of sale origin: `moduleSource` (`module_source`) and `posSource` (`pos_source`)
  - Exchange rate `multicurrencyRate` (`multicurrency_tx`), with `multicurrencyRateValue`, only saved when creating the order. Dolibarr uses the currency's current rate when it is not sent
  - Read-only, never encoded: `billed`, which changes with `POST /orders/{id}/setinvoiced`, signature status `signedStatusCode` (`signed_status`), `totalLocalTax1` (`total_localtax1`) and `totalLocalTax2` (`total_localtax2`), the codes `paymentMethodCode` (`mode_reglement_code`), `paymentTermsCode` (`cond_reglement_code`), `availabilityCode` (`availability_code`) and `sourceReasonCode` (`demand_reason_code`), incoterms label `incotermsLabel` (`label_incoterms`), and totals in the order currency `multicurrencyTotalExclTax` (`multicurrency_total_ht`), `multicurrencyTotalTax` (`multicurrency_total_tva`) and `multicurrencyTotalInclTax` (`multicurrency_total_ttc`), with their `Value` numbers and those of the local tax totals
- Missing supplier order fields on `DolibarrSupplierOrder`, from the Dolibarr `CommandeFournisseur` object:
  - Default warehouse for the goods to receive `warehouseId` (`fk_warehouse`), `depositPercent` (`deposit_percent`), with `depositPercentValue`, and default bank account `bankAccountId` (`fk_account`), saved on create and update
  - Incoterms `incotermsId` (`fk_incoterms`) and `incotermsLocation` (`location_incoterms`), and exchange rate `multicurrencyRate` (`multicurrency_tx`), with `multicurrencyRateValue`. Dolibarr only saves them when creating the order: `PUT /supplierorders/{id}` ignores them
  - Read-only, never encoded: the codes `paymentMethodCode` (`mode_reglement_code`) and `paymentTermsCode` (`cond_reglement_code`), `totalLocalTax1` (`total_localtax1`) and `totalLocalTax2` (`total_localtax2`), incoterms label `incotermsLabel` (`label_incoterms`), and totals in the order currency `multicurrencyTotalExclTax` (`multicurrency_total_ht`), `multicurrencyTotalTax` (`multicurrency_total_tva`) and `multicurrencyTotalInclTax` (`multicurrency_total_ttc`), with their `Value` numbers and those of the local tax totals
  - `dateApproved2`, the second approval date, and `isBilled`
- Missing line fields on `CommonCommercialTransactionObjectLine`, for quote, order, customer invoice, contract, supplier invoice and supplier order lines:
  - Product type `productTypeCode` (`product_type`), with `productType`, service dates `dateStart` (`date_start`) and `dateEnd` (`date_end`), with `dateStarted` and `dateEnded`, and unit `unitId` (`fk_unit`)
  - Tax code `taxCode` (`vat_src_code`), local tax rates `localTax1Rate` (`localtax1_tx`) and `localTax2Rate` (`localtax2_tx`), and tax flags `infoBits` (`info_bits`), with `isTaxNPR`
  - Unit price in the transaction currency `multicurrencyUnitPriceExclTax` (`multicurrency_subprice`), only sent on quote lines
  - Read-only, never encoded: local tax types `localTax1Type` (`localtax1_type`) and `localTax2Type` (`localtax2_type`), local tax totals `totalLocalTax1` (`total_localtax1`) and `totalLocalTax2` (`total_localtax2`), totals in the transaction currency `multicurrencyTotalExclTax` (`multicurrency_total_ht`), `multicurrencyTotalTax` (`multicurrency_total_tva`) and `multicurrencyTotalInclTax` (`multicurrency_total_ttc`), `productDescription` (`product_desc`) and `productBarcode` (`product_barcode`)
- `CommonCustomerCommercialTransactionObjectLine`, a new base class for `DolibarrQuoteLine`, `DolibarrOrderLine` and `DolibarrInvoiceLine`, with the fields only customer lines have: custom `label`, parent line `parentLineId` (`fk_parent_line`), fixed discount `discountId` (`fk_remise_except`), buying price `buyPriceExclTax` (`pa_ht`), supplier price `supplierPriceId` (`fk_fournprice`), and the read-only `marginRate` (`marge_tx`) and `markRate` (`marque_tx`)
- Buying price `buyPriceExclTax` (`pa_ht`), with `buyPriceExclTaxValue`, and supplier price `supplierPriceId` (`fk_fournprice`) on `DolibarrContractLine`. Updating a contract line without them made Dolibarr compute the buying price again and clear the supplier price. The supplier price is also sent as `fk_fourn_price`, the key `PUT /contracts/{id}/lines/{lineid}` reads
- External reference `refExt` (`ref_ext`) on `DolibarrOrderLine` and `DolibarrInvoiceLine`, and situation progress `situationPercent` (`situation_percent`) on `DolibarrInvoiceLine`
- Missing contract fields on `DolibarrContract`: external reference `refExt` (`ref_ext`), saved on create and update, and exchange rate `multicurrencyRate` (`multicurrency_tx`), only saved on creation, from Dolibarr v25. Both were decoded but never sent, and are now in the initialiser
- More invoice line fields on `DolibarrInvoiceLine`: line of the previous situation invoice `previousLineId` (`fk_prev_id`), saved when adding the line but not when updating it, and the read-only lot or serial number `batch` and warehouse `warehouseId` (`fk_warehouse`), on Dolibarr v19+
- More order line fields on `DolibarrOrderLine`: customer line reference `customerRef` (`ref_customer`, Dolibarr develop), saved when adding the line but not when updating it, and the read-only product details `productToBatch` (`product_tobatch`), `weight`, `weightUnits` (`weight_units`), `volume`, `volumeUnits` (`volume_units`) and `packaging` (v22+)
- More supplier order line fields on `DolibarrSupplierOrderLine`: supplier price `supplierPriceId` (`fk_fournprice`), sent as `fk_prod_fourn_price`, the key `POST /supplierorders/{id}/lines` reads (Dolibarr v23+), and the read-only parent line `parentLineId` (`fk_parent_line`), `productToBatch` (`product_tobatch`), `stockableProduct` (`stockable_product`, v24+) and `packaging`, with `packagingValue`
- External reference `refExt` (`ref_ext`) is sent by `DolibarrSupplierOrder` and in its initialiser. Dolibarr only saves it on update, clears it when it is missing, and never returns it
- The new line rates, prices and totals have `Value` numbers
- Updating a quote line keeps the fields missing from the body: set a field to an empty string, or a date to `0`, to clear it
- Missing intervention fields on `DolibarrIntervention`, from the Dolibarr `Fichinter` object:
  - PDF model `pdfModel` (`model_pdf`), only saved on creation: `PUT /interventions/{id}` ignores it
  - Read-only, never encoded: signature status `signedStatusCode` (`signed_status`, Dolibarr v21+) and linked objects `linkedObjectsIds`
- Read-only `specialCode` (`special_code`, Dolibarr v25+) on `DolibarrInterventionLine`, and `arrayOptions` in its initializer
- Read-only `quantity` (`qty`) on `DolibarrInterventionLine`, the duration in hours computed by Dolibarr, with `quantityValue`
- Canceled intervention status `DolibarrObjectStatus.interventionCanceled` (`9`, Dolibarr v25+), which decoded as `unknown`
- `CommonPayableCommercialTransactionObject`, a new base class for `DolibarrQuote`, `DolibarrOrder`, `DolibarrInvoice`, `DolibarrSupplierOrder` and `DolibarrSupplierInvoice`, between them and `CommonCommercialTransactionObject`, with their payment details
- Read-only payment method code `paymentMethodCode` (`mode_reglement_code`) and payment terms code `paymentTermsCode` (`cond_reglement_code`) on `DolibarrQuote` and `DolibarrInvoice`, never encoded, as on the orders and supplier invoices
- Missing warehouse fields on `DolibarrWarehouse`, from the Dolibarr `Entrepot` object, saved on create and update:
  - `fax`, and `countryCode` (`country_code`), which Dolibarr v23+ doesn't return and Dolibarr v22+ uses when the country ID isn't set
  - Since Dolibarr v23: state `stateId` (`fk_departement`), `barcode` and `barcodeType` (`barcode_type`), usage `usageCode` (`warehouse_usage`), with `isExternal`, and PDF model `pdfModel` (`model_pdf`), which older versions return but don't save
- Warehouse status `DolibarrObjectStatus.warehouseOpenInternal` (`2`), open for internal stock operations only, which decoded as `unknown`
- Missing fields on `DolibarrStockMovement`: lot or serial number `batch`, and sell-by and eat-by dates `sellBy` (`sellby`) and `eatBy` (`eatby`), with `sellByDate` and `eatByDate`. They are sent on creation under the keys of both Dolibarr v23+ and earlier versions
- The origin `originType` and `originId` and the date `dateModify` (`datem`) of `DolibarrStockMovement`, which were only decoded, are now sent on creation. The API only accepts a day for the date: leave `dateModify` unset to record the current time
- `entityId` and the audit fields `creationTimestamp`, `modificationTimestamp`, `validationTimestamp`, `creationUserId`, `modificationUserId` and `validationUserId` in the initialisers of every `CommonBusinessObject` subclass
- Inherited fields missing from initialisers: `linkedObjectsIds` on `DolibarrQuote`, `DolibarrOrder` and `DolibarrShipment`, the exchange rate, totals in the document currency, local taxes and incoterms on `DolibarrInvoice`, `DolibarrQuote`, `DolibarrContract` and `DolibarrShipment`, `refExt` on `DolibarrShipment`, and `arrayOptions` on every line
- Numbers `totalExclTaxValue`, `totalTaxValue` and `totalInclTaxValue` on `DolibarrExpenseReport`, `priceExclTaxValue`, `priceInclTaxValue`, `priceMinExclTaxValue`, `priceMinInclTaxValue` and `taxRateFraction` on `DolibarrProduct`, and `isBilled` on `DolibarrOrder`
- `init(copying:)` and `copy(_:)` on `DolibarrProductSupplierPrice`, `DolibarrDocument` and `MulticompanyEntity`
- Documentation of the properties of `DolibarrProduct`, `DolibarrWarehouse`, `DolibarrStockMovement`, `DolibarrDocument` and `DolibarrCategory`
- Missing read-only fields on `DolibarrExpenseReport`: local tax totals `totalLocalTax1` (`total_localtax1`) and `totalLocalTax2` (`total_localtax2`), with their `Value` numbers, user names `userBeneficiaryName` (`user_author_infos`), `userApproverName` (`user_validator_infos`) and `userValidatedByName` (`user_valid_infos`), and `linkedObjectsIds`
- Missing fields on `DolibarrExpenseReportLine`, from the Dolibarr `ExpenseReportLine` object:
  - Project `projectId` (`fk_project`), vehicle tax category `vehicleCategoryId` (`fk_c_exp_tax_cat`), attached file `attachedFileId` (`fk_ecm_files`) and tax code `taxCode` (`vat_src_code`), saved when adding and updating a line. The tax code is sent with the rate, as `20 (CODE)`. Dolibarr only returns the project ID from `GET /expensereports/{id}/lines`, not in the lines of a report
  - Read-only, never encoded: `expenseReportId` (`fk_expensereport`), `projectRef` (`projet_ref`), `projectTitle` (`projet_title`), `feeTypeAccountingCode` (`type_fees_accountancy_code`), `ruleWarningMessage` (`rule_warning_message`), and local tax rates, types and totals, named as on the commercial lines, with their `Value` numbers
  - `arrayOptions` in its initialiser

### Changed
- Fields shared by the commercial documents moved from their models to `CommonCommercialTransactionObject`: external reference `refExt`, exchange rate `multicurrencyRate` and totals `multicurrencyTotalExclTax`, `multicurrencyTotalTax` and `multicurrencyTotalInclTax`, local taxes `totalLocalTax1` and `totalLocalTax2`, with their `Value` numbers, and incoterms `incotermsId`, `incotermsLocation` and `incotermsLabel`. Property names don't change, and the models' initialisers keep their parameters. `DolibarrInvoice`, `DolibarrContract` and `DolibarrShipment` now also decode and compare the ones they didn't have, without encoding them, except `refExt` on `DolibarrInvoice` and `DolibarrContract`, and `multicurrencyRate` on `DolibarrContract`. An empty `incotermsLocation` on `DolibarrShipment` is no longer encoded, as on the other objects
- PDF model `pdfModel` (`model_pdf`) and last main document `lastMainDoc` (`last_main_doc`) of the commercial documents moved from their models to `CommonCommercialTransactionObject`. Property names, the models' initialisers and the encoded bodies don't change: `DolibarrShipment` still doesn't encode `lastMainDoc`. Both now also decode from a number on every document, as they did on `DolibarrShipment`
- Payment method `paymentMethodId`, payment terms `paymentTermsId`, bank account `bankAccountId`, and the read-only `paymentMethodCode` and `paymentTermsCode` moved from the quote, order and invoice models to `CommonPayableCommercialTransactionObject`. Property names, the models' initialisers and the encoded body don't change: an empty string is still only sent by `DolibarrInvoice` and `DolibarrSupplierInvoice`
- `DolibarrSupplierOrder.billed` is read-only and no longer encoded, as on `DolibarrOrder`: Dolibarr never saves it from the body. It changes with `POST /supplierorders/{id}/setinvoiced` and `setuninvoiced`
- `productTypeCode`, `dateStart` and `dateEnd` of `DolibarrSupplierInvoiceLine`, and `dateStart`, `dateEnd` and `unitId` of `DolibarrContractLine`, are inherited from `CommonCommercialTransactionObjectLine`. A `0` contract line date decodes as `nil`
- **Breaking:** the creation, modification and validation dates and users use the properties inherited from `CommonBusinessObject` on `DolibarrInvoice`, `DolibarrQuote`, `DolibarrOrder`, `DolibarrSupplierOrder`, `DolibarrSupplierInvoice`, `DolibarrContract`, `DolibarrIntervention`, `DolibarrExpenseReport`, `DolibarrAgendaEvent`, `DolibarrTicket`, `DolibarrLeave` and `DolibarrUser`. They are no longer encoded nor compared, except the validation date of `DolibarrSupplierOrder`, which Dolibarr clears when it is missing. The old properties, such as `dateCreation` and `userAuthorId`, are deprecated aliases, and their initialiser parameters are replaced by the inherited names, after `notePrivate`
- **Breaking:** renamed properties and initialiser parameters, with the old property names as deprecated aliases: `clientRef` to `customerRef` on `DolibarrInvoice`, `DolibarrQuote`, `DolibarrOrder` and `DolibarrIntervention`, `signedStatus` to `signedStatusCode` on `DolibarrContract`, `socid` to `thirdPartyId` on `DolibarrContact` and `DolibarrUser`, `reference` to `ref` on `DolibarrProject`, and the number `budget` to `budgetAmountValue` on `DolibarrTask`
- **Breaking:** `externalContactIds` and `internalContactIds` of `DolibarrIntervention` are arrays of IDs, `[String]`, as on the other objects, instead of dictionaries. With `contact_list=0`, only the ID of each contact is decoded
- **Breaking:** encoding no longer checks values, which is left to Dolibarr. `DolibarrPayment`, `DolibarrBankAccountLine`, `DolibarrBankTransfer`, `DolibarrTicketMessage` and `DolibarrTaskTimeSpent` leave out a missing or unusable value instead of throwing `EncodingError`, and the progress of `DolibarrTicket` and `DolibarrTaskTimeSpent` is sent as it is instead of being limited to 0-100
- `init(copying:)` and `copy(_:)` copy the lines of a document instead of sharing them with the source
- `DolibarrDocument` encodes and compares all its fields instead of only its ID and file name
- The service counts of `DolibarrContract` are read-only and no longer encoded
- Unset values are no longer encoded: a `0` validity end or delivery date on `DolibarrQuote`, a `0` start, end or closing date and an empty contract ID on `DolibarrIntervention`, a `0` date on `DolibarrExpenseReportLine`, and an empty source invoice, source reason, module or terminal on `DolibarrInvoice`, and source invoice, subtype or template invoice on `DolibarrSupplierInvoice`
- `DolibarrQuote` defaults to the draft status `0`, `DolibarrContact.socialnetworks` to `nil`, and every parameter of the `DolibarrExpenseReportLine` initialiser has a default value

### Fixed
- `DolibarrQuote` decodes `datep` returned as a string, and `user_author_id`, the payment method, payment terms, availability, shipping method and source reason IDs, and the contact IDs returned as numbers, which failed to decode
- `DolibarrQuote` decodes a `0` validation date `dateV` (`datev`), validity end date `validityEndDate` (`fin_validite`) or delivery date `deliveryDate` (`delivery_date`) as `nil` instead of a 1970 date, and a missing or `null` quote date `dateP` (`datep`) as `0` instead of failing
- `DolibarrOrder` decodes a `0` or `"0"` order date `dateOrder` (`date`), delivery date `deliveryDate` (`delivery_date`), creation date or validation date as `nil`: `dateOrdered` and `dateDelivery` returned a 1970 date, and the `0` didn't round trip
- Commercial transactions, `CommonCommercialTransactionObject`, decode the third party ID `thirdPartyId` (`socid`) and the `ref` returned as numbers, which failed to decode quotes, orders, invoices, contracts and shipments
- `DolibarrInvoice` decodes the invoice date `date` returned as a string, which failed to decode, and a missing or `null` one as `0`, and decodes a `0` validation date `dateValidation` (`date_validation`) as `nil`, which is no longer sent back as `0`
- `DolibarrSupplierInvoice` decodes the invoice date `date` returned as a string, which failed to decode, and a missing or `null` one as `0`, and decodes a `0` or `"0"` creation date `dateCreation` (`datec`), validation date `dateValidation` (`date_validation`) or due date `dueDate` (`date_echeance`) as `nil`: `dateDue` returned a 1970 date, and the `0` didn't round trip
- `DolibarrSupplierOrder` decodes a `0` or `"0"` order date `dateOrder` (`date_commande`), delivery date `deliveryDate` (`delivery_date`), creation, validation or approval date as `nil`: `dateOrdered`, `dateApproved` and `dateDelivery` returned a 1970 date, and the `0` didn't round trip. It also decodes `user_author_id`, `user_approve_id`, `user_approve_id2` and the payment method and payment terms IDs returned as numbers, which failed to decode
- `DolibarrOrder`, `DolibarrInvoice` and `DolibarrSupplierInvoice` decode the payment method ID `paymentMethodId` (`mode_reglement_id`) and payment terms ID `paymentTermsId` (`cond_reglement_id`) as a number too, which failed to decode, as `DolibarrQuote` and `DolibarrSupplierOrder` already did
- Updating a `DolibarrSupplierOrder` no longer clears its validation date: `PUT /supplierorders/{id}` saves it from `date_validation`, now sent with `date_valid`
- Updating an order or customer invoice line no longer clears its label, external reference, service dates, unit, parent line, buying price and local tax rates, and updating an invoice line no longer resets its situation progress to 100%: Dolibarr clears the fields missing from the body, and the models didn't have them
- `DolibarrQuoteLine` decodes the quote ID `quoteId` (`fk_propal`) returned as a number, which failed to decode
- `DolibarrIntervention` decodes a `0` or `"0"` start, end, creation, modification, validation or closing date as `nil`: `dateStarted`, `dateEnded` and `dateClosed` returned a 1970 date. It also decodes a `0` contract ID `contractId` (`fk_contrat`) as `nil`, as for the project, and an empty creation or modification date, and the third party, contract and user IDs, `ref` and `duration` returned as numbers, which failed to decode
- `DolibarrIntervention` decodes `externalContactIds` (`contacts_ids`) and `internalContactIds` (`contacts_ids_internal`) returned as arrays of IDs, the default of `GET /interventions/{id}` on Dolibarr v22+, as well as dictionaries: an intervention with a contact failed to decode
- `DolibarrInterventionLine` decodes a line without a date, which made the whole intervention fail to decode, with a `0` `dateIntervene` (`date`), which isn't encoded, and `duration` and `fk_fichinter` returned as numbers
- `DolibarrStockMovement` drops the `options_` prefix of its extra fields, as the other objects do
- Zero dates of `DolibarrContract`, `DolibarrContractLine`, `DolibarrProject`, `DolibarrTask`, `DolibarrExpenseReport`, `DolibarrAgendaEvent`, `DolibarrTicket` and `DolibarrStockMovement` decode as `nil` instead of a 1970 date
- A number returned instead of a string, or the reverse, no longer fails to decode on `DolibarrThirdParty`, `DolibarrContact`, `DolibarrProduct`, `DolibarrWarehouse`, `DolibarrStockMovement`, `DolibarrProject`, `DolibarrTask`, `DolibarrExpenseReport`, `DolibarrAgendaEvent`, `DolibarrDocument` and the commercial documents and their lines
- Documents returned without `lines`, and expense reports without approval, refusal or cancellation dates, no longer fail to decode
- Updating an expense report line no longer clears its vehicle tax category and attached file on Dolibarr v23 and v24, or its tax code
- `DolibarrExpenseReportLine` decodes a line whose fee type was deleted from Dolibarr, with an empty `feeTypeLabel`, which made the whole expense report fail to decode
- Copying a `DolibarrExpenseReport` keeps `userApprovedById` and `userRefusedById`, which were left out
- `createdByUserId` and `creationUserId` of a decoded `DolibarrExpenseReport` return the user who created it (`fk_user_creat`) instead of its beneficiary (`fk_user_author`), or `nil` when Dolibarr doesn't return the creator

## [0.81.0] - 2026-12-16

### Added
- Bank account lines, `DolibarrBankAccountLine`, the Dolibarr `AccountLine` object, to list the lines of a bank account with `GET /bankaccounts/{id}/lines`, and add, update and delete lines:
  - Operation date `dateTimestamp` (`dateo`, sent as `date`) and value date `valueDateTimestamp` (`datev`), with `date` and `valueDate`, payment type `typeCode` (`fk_type`, sent as `type`), `label`, signed `amount`, with `amountValue` and `isCredit`, cheque number `chequeNumber` (`num_chq`, sent as `cheque_number`), issuer `chequeIssuer` (`emetteur`, sent as `cheque_writer`) and bank `chequeBank` (`bank_chq`, sent as `cheque_bank`), and statement number `statementNumber` (`num_releve`)
  - Write only: `categoryId` (`category`) and `accountingCode` (`accountancycode`)
  - Read-only: `accountId` (`fk_account`), `ref`, creation date `dateCreationTimestamp` (`datec`), `amountMainCurrency` (`amount_main_currency`), `note`, `accountRef` (`bank_account_ref`), `accountLabel` (`bank_account_label`), `isReconciled` (`rappro`), cheque deposit `chequeReceiptId` (`fk_bordereau`), `userAuthorId` (`fk_user_author`) and `userReconciledId` (`fk_user_rappro`)
  - Encoded as the body of `POST /bankaccounts/{id}/lines`, which requires the date, type, label and amount. `PUT /bankaccounts/{id}/lines/{line_id}` (v20+) only reads the label from the same body
  - The lines route has no limit, page or sort: filter it with `sqlfilters`. A cash account only accepts `LIQ` lines
- Internal transfers, `DolibarrBankTransfer`, the body of `POST /bankaccounts/transfer`, with `fromAccountId` (`bankaccount_from_id`), `toAccountId` (`bankaccount_to_id`), `dateTimestamp` (`date`), `label` (`description`), `amount`, `amountTo` (`amount_to`), required between currencies, and `chequeNumber` (`cheque_number`). `DolibarrBankTransferResult` decodes the response, with the IDs of the two lines added, `fromLineId` and `toLineId`
- Bank line links, `DolibarrBankAccountLineLink`, from `GET /bankaccounts/{id}/lines/{line_id}/links`: the payment, third party, user, transfer or other object a line records, with `objectId` (`url_id`), `url`, `label`, `typeCode` (`type`) with `type` and `LinkType`, and `lineId` (`fk_bank`)
- Bank account details on `DolibarrBankAccount`: `bankAddress` (`address`, or `domiciliation`), `iban` (`iban`, or `iban_prefix`), `bic`, `number`, `bankCode` (`code_banque`), `branchCode` (`code_guichet`), `ribKey` (`cle_rib`), `ownerName` (`owner_name`, or `proprio`), `ownerAddress`, `ownerZip`, `ownerTown`, `ownerCountryId`, `countryId`, `isReconcilable` (`rappro`), `minAllowed` and `minDesired`, with `minAllowedValue` and `minDesiredValue`, `accountingAccount` (`account_number`), `accountancyJournalId` (`fk_accountancy_journal`), `comment` and `url`, and `isCash`
- Bank rights helpers on `DolibarrUserPermissionsBank`: `canReadBankAccounts` (`lire`), `canModifyBankLines` (`modifier`), `canTransfer` (`configurer`, the right the transfer route checks) and `canReconcile` (`consolidate`)

### Changed
- Documented that `DolibarrBankAccount.balance` is only computed by `GET /bankaccounts` since Dolibarr v22 and by `GET /bankaccounts/{id}?includebalance=1` on Dolibarr develop: older lists, and `GET /bankaccounts/{id}` up to v23, return an uncomputed `0`. `GET /bankaccounts/{id}/balance` (v21+) returns the balance

### Fixed
- `DolibarrStatusSuccess.dolibarrVersion` decodes the version returned as a number: since Dolibarr v24.0.4, `GET /status` returns `24` instead of `"24.0.4"` to non-admin users, which failed to decode. It is decoded as `"24.0"`

## [0.80.0] - 2026-12-08

### Added
- `DolibarrUserGroup.members`, the users in the group, decoded from `GET /users/groups/{group}?load_members=1`, where Dolibarr returns them as an object keyed by user ID, and sorted by ID. Empty when Dolibarr doesn't load them: the lists of groups never do, and Dolibarr v23+ strips them from the response

## [0.79.0] - 2026-12-08

### Added
- Leave requests, `DolibarrLeave`, the Dolibarr `Holiday` object of the `/holidays` API added in Dolibarr v23, to request leave, list, read, create, update and delete leave requests:
  - Employee `userId` (`fk_user`), leave type `typeId` (`fk_type`), approver `approverId` (`fk_validator`), `description`, first and last days `dateStart` (`date_debut`) and `dateEnd` (`date_fin`), with `dateStarted` and `dateEnded`
  - Half days, `halfDayCode` (`halfday`), with `startsInAfternoon`, `endsInMorning` and `DolibarrLeave.halfDayCode(startsInAfternoon:endsInMorning:)`
  - Read-only: `ref`, the GMT days `dateStartGMT` (`date_debut_gmt`) and `dateEndGMT` (`date_fin_gmt`), approval, refusal and cancellation dates and users, `dateApprove` (`date_approval`), `userApprovedById` (`fk_user_approve`), `dateRefuse` (`date_refuse`), `userRefusedById` (`fk_user_refuse`), `detailRefused` (`detail_refuse`), `dateCancel` (`date_cancel`) and `userCanceledById` (`fk_user_cancel`), and creator `userCreateId` (`fk_user_create`)
  - The body never sends the ref, the status or the workflow fields, which Dolibarr refuses: they change through the `validate`, `approve`, `refuse`, `cancel` and `reopen` routes. `fk_validator` is only sent when creating, as Dolibarr refuses it on update
  - Timestamps and IDs are decoded from a number, a numeric string, an empty string or `null`, as Dolibarr v23 returns empty strings
- Leave statuses in the new `.leave` domain: `leaveDraft` (`1`), `leaveAwaitingApproval` (`2`), `leaveApproved` (`3`), `leaveCanceled` (`4`) and `leaveRefused` (`5`), listed in `DolibarrObjectStatus.leaves`
- `DolibarrLeaveRefusal`, the body of `POST /holidays/{id}/refuse`, with the required reason (`detail_refuse`)
- `DolibarrLeaveType`, a leave type from `GET /setup/dictionary/holiday_types`, with `affect` and `affectsBalance`, the notice `delay`, `newByMonth` (`newbymonth`) and `countryId` (`fk_country`)
- `DolibarrPublicHoliday`, a public holiday from `GET /setup/dictionary/public_holiday`, with a fixed `day`, `month` and `year` or a moving `dayRule` (`dayrule`), and `countryId` (`fk_country`)
- Leave rights in `DolibarrUserPermissions.leave` (`holiday`), `DolibarrUserPermissionsLeave`, with `canReadOwnLeave`, `canReadAllLeave`, `canRequestLeave`, `canRequestLeaveForAll`, `canDeleteLeave`, `canApproveLeave` and `canSetUpLeave`
- Customer shipments, `DolibarrShipment`, the Dolibarr `Expedition` object of the `/shipments` API, to list, read, create, update and delete shipments:
  - Customer reference `customerRef` (`ref_customer`, or the legacy `ref_client`), shipped order `originType` (`origin_type`, or the legacy `origin`) and `originId` (`origin_id`), shipping method `shippingMethodId` (`shipping_method_id`), `trackingNumber` (`tracking_number`), shipping date `dateShipping` (`date_shipping`, or `date_expedition`) and planned delivery date `deliveryDate` (`date_delivery`), with `dateShipped` and `dateDelivery`
  - Package `weight` (`trueWeight`), `width` (`trueWidth`), `height` (`trueHeight`), `depth` (`trueDepth`), `weightUnits` (`weight_units`) and `sizeUnits` (`size_units`), delivery address `deliveryAddressId` (`fk_delivery_address`), `incotermsId` (`fk_incoterms`), `incotermsLocation` (`location_incoterms`) and `pdfModel` (`model_pdf`)
  - Read-only: shipping method code `shippingMethodCode` (`shipping_method`), `trackingUrl` (`tracking_url`), `lastMainDoc` (`last_main_doc`) and `billed`, with `isBilled`
  - `POST /shipments` requires the third party, `originType` and `originId`. The body sends the order as both `origin_type`, required by the API, and `origin`, which Dolibarr v18 reads to link the shipment to its order
  - Dolibarr reads the weight and dimensions under other names when creating, so the body sends both `weight`, `sizeW`, `sizeH` and `sizeS` for `POST` and `trueWeight`, `trueWidth`, `trueHeight` and `trueDepth` for `PUT`, and the shipping date as both `date_shipping` and `date_expedition`
  - The lines are only sent when creating a shipment: they change through the line routes. The status is never sent: it changes through the `validate`, `close` and, on Dolibarr develop, `settodraft` routes
  - Decodes the Dolibarr v18 to develop payloads, including the shipments without an order of Dolibarr develop (`SHIPMENT_STANDALONE`)
- Shipment lines, `DolibarrShipmentLine`, the Dolibarr `ExpeditionLigne` object, inheriting `CommonBusinessObjectLine`, as the `/shipments` API removes the line taxes, discount and totals:
  - Shipped order line `originLineId` (`fk_elementdet`, or the legacy `fk_origin_line` and `origin_line_id`), order `originId` (`fk_element`, or `origin_id`) and `originType` (`element_type`, or `origin_type`), sent under both names, warehouse `warehouseId` (`entrepot_id`) and shipped quantity `quantityShipped` (`qty_shipped`, sent as `qty`)
  - Product `productId` (`fk_product`), `description` (`description`, or `desc`) and unit `unitId` (`fk_unit`), read by Dolibarr develop for the lines of a shipment without an order
  - Read-only: `shipmentId` (`fk_expedition`), ordered quantity `quantityOrdered` (`qty_asked`), `productRef`, `productLabel`, `productTypeCode` (`product_type`) with `productType`, `productToBatch` (`product_tobatch`), `label`, `unitPriceExclTax` (`subprice`), product `weight`, `weightUnits`, `volume` and `volumeUnits`
  - When a line ships from several warehouses, Dolibarr groups it with no `warehouseId`: `warehouseDetails` (`details_entrepot`) lists each warehouse with `DolibarrShipmentLineWarehouse`, with its `warehouseId`, `quantityShipped` and `lineId`
  - Lots and serial numbers in `batches` (`detail_batch`) with `DolibarrShipmentLineBatch`, with its `batch`, `quantity` (`qty`), stock record `originStockId` (`fk_origin_stock`), `warehouseId` (`fk_warehouse`), and sell-by and eat-by dates `sellBy` and `eatBy`, with `sellByDate` and `eatByDate`. The body only sends `fk_origin_stock` and `qty`, which Dolibarr develop reads in the lines of `POST /shipments`
- Shipment statuses in the new `.shipment` domain: `shipmentClosed` (`2`, "Processed" in Dolibarr: delivered) and `shipmentInProgress` (`3`, defined since Dolibarr v20 but rarely used), listed in `DolibarrObjectStatus.shipments` with `canceled`, `draft` and `validated`
- `linkedShipmentIds` on commercial transactions, the shipments linked to an order or an invoice (`linkedObjectsIds.shipping`)
- Shipment rights in `DolibarrUserPermissions.shipment` (`expedition`), `DolibarrUserPermissionsShipment`, with `canReadShipments`, `canCreateShipments`, `canValidateShipments`, `canDeleteShipments`, `canSendShipments` and `canExportShipments`

### Changed
- Commercial transactions decode a missing or `null` total as `0.00`: a missing total failed to decode, and a `null` total decoded as an empty string. Dolibarr develop leaves the totals of a shipment without an order unset
- Business objects decode their `id` from a string or a number: Dolibarr develop returns the ID of a shipment, or of a leave request, as a number

## [0.78.1] - 2026-12-07

### Changed
- Added SwiftLint GitHub CI workflow (strict, with PR annotations) and SwiftLint configuration
- Cleaned whitespace and formatting to pass SwiftLint

## [0.78.0] - 2026-12-07

### Added
- User identity, contact, address, employment and hierarchy fields, to read, create and update users with `GET`, `POST` and `PUT /users`:
  - Identity: `DolibarrUser.civilityCode` (`civility_code`), `gender`, `birth`, `lang`, and the read-only `photo`, in the user's `<id>/photos/` directory, downloaded with the `user` module part
  - Contact: `email`, `personalEmail` (`personal_email`), `officePhone` (`office_phone`), `officeFax` (`office_fax`), `userMobile` (`user_mobile`), `personalMobile` (`personal_mobile`), `socialnetworks` and the HTML `signature`
  - Address: `address`, `zipCode` (`zip`), `city` (`town`), `countryId` (`country_id`) and `countryCode` (`country_code`)
  - Employment: `employee`, `job`, `refEmployee` (`ref_employee`), `dateEmployment` (`dateemployment`) and `dateEmploymentEnd` (`dateemploymentend`)
  - Hierarchy: `expenseValidatorId` (`fk_user_expense_validator`) and `holidayValidatorId` (`fk_user_holiday_validator`), next to the existing `supervisorId` (`fk_user`)
  - Read-only: the third party and contact of an external user, `socid` and `contactId` (`contact_id`), and the last and previous login dates, `dateLastLogin` (`datelastlogin`) and `datePreviousLogin` (`datepreviouslogin`), with `dateLastLoggedIn` and `datePreviousLoggedIn`
  - Write-only `password` (`pass`), only sent when not empty: Dolibarr never returns it, and only lets an admin set it
  - `isAdmin`, `isEmployee` and `isExternal`
  - Timestamps and IDs are decoded from a number, a numeric string, an empty string or `null`, and `0` or an empty value decodes as `nil`
  - Salary and HR personal information (`salary`, `thm`, `tjm`, `national_registration_number`) aren't mapped: Dolibarr strips them for users without the rights to read them, and refuses them on update
- `DolibarrUser` conforms to `DolibarrPeopleObject` and `Locatable`. `name` is the full name, or the login when the user has no name
- User statuses in the new `.user` domain: `userDisabled` (`0`) and `userEnabled` (`1`), listed in `DolibarrObjectStatus.users`, and `DolibarrUser.status`
- `DolibarrUser.dateModified` reads the user's `datem`
- `DolibarrUserGroup`, a user group from `GET /users/groups`, `GET /users/groups/{group}` or `GET /users/{id}/groups`, with its name (`name`, or the legacy `nom`), description and entity
- User management rights are public in `DolibarrUserPermissionsUser`, with `canReadUsers`, `canCreateUsers`, `canDeleteUsers`, `canChangeUsersPassword`, `canUpdateSelf`, `canChangeOwnPassword` and `canReadGroups`

### Changed
- The `DolibarrUser` body sends the status as both `status` and `statut`, as users have no status route and Dolibarr v18 reads only `statut`
- The `DolibarrUser` body only sends `admin` when it is `"1"`: Dolibarr refuses `"0"` as a change or a reset of the admin flag, even when creating a user
- The `DolibarrUser` body sends `fk_user`, which wasn't sent before. Like the validators, it isn't sent when unset, and an empty string clears it
- `DolibarrUser` decodes `admin` and `login` from a string or a number, and a `null` last name as an empty string

### Fixed
- User permissions failed to decode when the `user` node, or one of its `self`, `user_advance`, `self_advance` or `group_advance` nodes, was missing, which Dolibarr does for a user without the matching rights: missing nodes now decode as empty

## [0.77.0] - 2026-12-06

### Added
- Third party barcode, `DolibarrThirdParty.barcode` (Dolibarr property **barcode**)
  - Dolibarr has no barcode type per third party: all use the type set up for third parties in the barcode module
  - An empty barcode is sent, so an update clears it
- Supplier invoice label, `DolibarrSupplierInvoice.label`, default bank account ID, `bankAccountId` (`fk_account`), only saved by Dolibarr on creation, and source invoice ID of a replacement invoice or a credit note, `sourceInvoiceId` (`fk_facture_source`)
- Supplier invoice line product type, `DolibarrSupplierInvoiceLine.productTypeCode` (`product_type`) and `productType`, and service start and end dates, `dateStart` (`date_start`) and `dateEnd` (`date_end`), with `dateStarted` and `dateEnded`
  - The dates are decoded from a number, a numeric string, an empty string or `null`, and `0` or an empty value decodes as `nil`
- Documentation of the supplier invoice and supplier invoice line create, update and delete routes

### Fixed
- Supplier invoice lines couldn't be added or updated with `POST /supplierinvoices/{id}/lines` and `PUT /supplierinvoices/{id}/lines/{lineid}`, which read `description` and `pu_ht`: the line body now sends the description and the unit price excluding tax under both `desc` and `description`, and `subprice` and `pu_ht`
  - `desc` and `subprice` are still sent for the lines of `POST /supplierinvoices`
- Business object lines sent an empty `rang`, which Dolibarr stores as position `0`: an empty sort order is no longer encoded, so Dolibarr picks the position of a new line, and a line without `rang` decodes with an empty sort order

## [0.76.1] - 2026-11-27

### Fixed
- Expense reports failed to decode on Dolibarr v25, which renamed `date_create` to `date_creation`: `date_create` is now optional, and `dateCreated` falls back to `date_creation`

## [0.76.0] - 2026-11-27

### Added
- Contract line expired flag, `DolibarrContractLine.isExpired`: an open service (status `4`) whose planned end date is in the past, as Dolibarr shows it
  - Dolibarr has no expired status code, so `status` stays the open status
- `DolibarrPayment`, a client or supplier invoice payment, decoded from two shapes:
  - a client payment from `GET /paiements` and `GET /paiements/{id}`, Dolibarr v23+
  - an entry of `GET /invoices/{id}/payments` or `GET /supplierinvoices/{id}/payments`, which has no ID: `id` is then built from the entry kind and `ref`, e.g. `payment-PAY2611-0001`, and the `YYYY-MM-DD HH:MM:SS` date string is read as GMT
  - `DolibarrPayment.lineType` (`typeline`, Dolibarr v21+) tells payments from credit notes, deposits and excess received used on the invoice (`discount`)
  - Encodes the body to add a payment, depending on `DolibarrPayment.invoiceKind`: `POST /invoices/paymentsdistributed` for a client invoice, which takes an amount, unlike `POST /invoices/{id}/payments`, or `POST /supplierinvoices/{id}/payments` for a supplier invoice, whose amount needs Dolibarr v19+
  - Encoding throws when the invoice ID, date, a positive amount, the payment type ID or the bank account ID is missing: Dolibarr requires a bank account on both routes
- `DolibarrBankAccount`, a bank or cash account from `GET /bankaccounts`, with its reference, label, type, closed flag, currency, bank name and balance
- Bank user permissions, `DolibarrUserPermissions.bank` (`banque`, `DolibarrUserPermissionsBank`), only returned with the Banque module: reading bank accounts needs `read` (`lire`)
  - Properties have English names: `read`, `modify` (`modifier`), `configure` (`configurer`), `consolidate`, `export`, `transfer` and `cheque`
- Read-only invoice payment totals, `DolibarrInvoice.totalPaid` (`totalpaid`), `totalCreditNotes` (`totalcreditnotes`), `totalDeposits` (`totaldeposits`) and `remainToPay` (`remaintopay`), returned by `GET /invoices` and `GET /invoices/{id}`
  - Decoded from a string or a number, never encoded, and they count in equality and hashing
- `DolibarrTicket`, a helpdesk ticket from `GET /tickets` and `GET /tickets/{id}`, with its subject, initial message, tracking ID, third party, project, contract, creator and assigned user, type, category and severity codes and labels, progress, read, last message and closing dates, contacts and linked objects
  - Ticket statuses in the new `.ticket` domain: `ticketNotRead` (`0`), `ticketRead` (`1`), `ticketAssigned` (`2`), `ticketInProgress` (`3`), `ticketNeedMoreInfo` (`5`), `ticketWaiting` (`7`), `ticketClosed` (`8`) and `ticketCanceled` (`9`), listed in `DolibarrObjectStatus.tickets`
  - The create and update body never includes the status, sends the third party as both `socid` and `fk_soc`, and only sends the assigned user on create, as Dolibarr v25 rejects a changed assigned user on update
  - Dolibarr never returns ticket notes, and `date_validation` is the read date, also available as `DolibarrTicket.dateRead`
- `DolibarrTicketMessage`, a ticket message from the `messages` of a single ticket, with its author, dates, content and private flag
  - Encodes the body to add a message, `POST /tickets/newmessage`: `track_id`, `message` and `private`. Encoding throws when the tracking ID or the message is empty
- Ticket dictionaries `DolibarrTicketType`, `DolibarrTicketCategory` and `DolibarrTicketSeverity`, from `GET /setup/dictionary/ticket_types`, `ticket_categories` and `ticket_severities`, with their default flag and the severity colour
- Ticket user permissions, `DolibarrUserPermissions.ticket` (`DolibarrUserPermissionsTicket`): `read`, `write`, `delete`, `manage_advance`, `export` and `view.all`

## [0.75.1] - 2026-11-26

### Fixed
- Orders failed to decode when `date` or `date_creation` was a string, e.g. on Dolibarr v20: both are now decoded from a string or a number

## [0.75.0] - 2026-11-26

### Added
- Document position, `DolibarrDocument.position`, decoded from a string or a number: the order Dolibarr shows an object's files and product photos in, Dolibarr v24+
- Document cover flag, `DolibarrDocument.cover`, Dolibarr v24+
- Document MIME type, `DolibarrDocument.contentType` (`content-type`), Dolibarr v23+
- Read-only third party logo file name, `DolibarrThirdParty.logo`, in the third party's `logos` directory
- Read-only contact photo file name, `DolibarrContact.photo`, in the contact's `photos` directory
  - Logo and photo are decoded but never encoded, an empty value decodes as `nil`, and both count in equality and hashing

### Fixed
- Business objects failed to decode when `entity` was a number: it is now decoded from a string or a number, e.g. an admin user's `0` without multicompany

## [0.74.0] - 2026-11-18

### Added
- Product supplier price description, discount amount, charges, NPR tax flag, multicurrency price, unit price and rate, delivery time, reputation, barcode and barcode type, packaging, status, and read-only creation and modification dates
- `DolibarrSupplierReputation`, with a computed `supplierReputationValue` on product supplier prices
- Computed numeric values for the new product supplier price fields and the minimum quantity
- Agenda event assigned contacts, `DolibarrAgendaEvent.contactsAssigned` (`socpeopleassigned`), keyed by contact ID
  - Send the full list on `PUT /agendaevents/{id}`: Dolibarr replaces all linked contacts with it, an empty dictionary removes them, `nil` keeps them
- Agenda event write-only main contact ID, `DolibarrAgendaEvent.contactId` (`contact_id`), which Dolibarr does not return
- `DolibarrAgendaEventContactAssigned`, an alias of `DolibarrAgendaEventUserAssigned`
- Public `DolibarrAgendaEventUserAssigned.init(id:mandatory:answerStatus:transparency:)`
- `DolibarrSocialNetwork`, a social networks dictionary entry (`GET /setup/dictionary/socialnetworks`, table `c_socialnetworks`), with its code, label, link template, icon and active flag
  - Dolibarr answers with a 400 error when the Social networks module is disabled

### Changed
- **Breaking:** `DolibarrProductSupplierPrice.supplierMinimumQuanity` renamed to `supplierMinimumQuantity`
- **Breaking:** `DolibarrProductSupplierPrice.supplierProductAvailability` is optional and decodes a null or zero availability as `nil`
- Product supplier prices no longer decode `price_base_type`, which held the product's value; it is only sent, defaulting to `HT`
- Product supplier prices encode every field `POST /products/{id}/purchase_prices` accepts and no read-only fields

### Fixed
- Adding or updating a product supplier price on a server with the multicurrency module stored a price of 0: the multicurrency price, rate and code are now sent
- `DolibarrAgendaEventUserAssigned.answerStatus` was never decoded or sent: it now maps to `answer_status`

## [0.73.0] - 2026-11-14

### Added
- `DolibarrTaskTimeSpent`, a task time spent entry, decoded from the `lines` of `GET /tasks/{id}?includetimespent=2`
  - Encodes the body to add (`POST /tasks/{id}/addtimespent`) or update (`PUT /tasks/{id}/timespent/{timespent_id}`) an entry, with a write-only `progress`
 
### Changed
- Removed `status` property from encoders except for business objects that require it

## [0.72.0] - 2026-11-12

### Added
- Read-only creation, modification and validation dates and user IDs on all business objects

### Changed
- **Breaking:** `DolibarrQuote.dateCreated` renamed to `dateQuoted`

## [0.71.0] - 2026-11-12

### Added
- Computed numeric properties on expense report lines, product supplier prices, projects and tasks

## [0.70.0] - 2026-11-12

### Added
- Computed numeric and date properties on commercial transactions, their lines, projects and stock movements

## [0.69.1] - 2026-11-12

### Fixed
- Common business object, commercial transaction object and their line base classes are now observable

## [0.69.0] - 2026-11-10

### Added
- Dolibarr organization (`/setup/company`) with logo file helpers

### Changed
- Multicompany entities decode a null or missing description, country, currency, visible and active state

## [0.68.0] - 2026-11-09

### Added
- Category type and color
- Category copying with `init(copying:)` and `copy(_:)`

### Changed
- Categories decode a numeric or string parent ID and type, and a null or missing description
- Categories always encode their description and color so they can be cleared, and never encode their type

## [0.67.0] - 2026-11-09

### Added
- Dolibarr availability (delivery delay) and business origin dictionaries
- Dolibarr third party representative
- Dolibarr downloaded document
- LaReponse article token

## [0.66.0] - 2026-11-05

### Added
- Dolibarr contract and contract line
- Contract and contract line statuses
- Contract user permissions
- Linked contract IDs on commercial transactions

### Changed
- Commercial transaction lines now decode numeric tax rates, discounts, totals, quantities and product IDs, and a null or missing special code

## [0.65.0] - 2026-11-05

### Added
- Project ID on commercial transactions, agenda events and warehouses

### Fixed
- Intervention and task project IDs returned as numbers now decode
- DolibarrOrder and DolibarrQuote inits now set ref

## [0.64.2] - 2026-11-02

### Fixed
- Document lists returned by Dolibarr v24 (no id, path, fullname, src_object_type, src_object_id) and files without an ECM entry now decode

## [0.64.1] - 2026-11-02

### Fixed
- Commercial transaction line unit prices (subprice, subprice_ttc) returned as numbers by Dolibarr v24 now decode

## [0.64.0] - 2026-10-30

### Added
- Category user permissions

## [0.63.0] - 2026-10-30

### Added
- Equatable overloading for all CommonBusinessObject and CommonBusinessObjectLine subclasses
- Supplier order second-level approval user permission

### Fixed
- DolibarrCategory and DolibarrObjectStatus equality now matches their hash

## [0.62.0] - 2026-10-29

### Added
- Dolibarr ordering method
- Supplier order ordering method ID and label

## [0.61.0] - 2026-10-28

### Added
- Supplier order and supplier invoice user permissions

## [0.60.0] - 2026-10-28

### Added
- CommonBusinessObject equatable overloading

## [0.59.0] - 2026-10-28

### Added
- Dolibarr supplier order and supplier order line
- Dolibarr supplier invoice and supplier invoice line

## [0.58.0] - 2026-07-08

### Added
- Multicompany user permissions

## [0.57.0] - 2026-07-07

### Added
- Dolibarr external Multicompany module
- Dolibarr product supplier price

### Changed
- Updated Dolibarr product stock warehouse decoding

## [0.56.0] - 2026-07-01

### Added
- Common business object line, Dolibarr expense report line and Dolibarr intervention line equality methods

### Changed
- Updated Dolibarr expense report line tax rate decoding/encoding

## [0.55.0] - 2026-07-01

### Added
- Dolibarr expense report line `dateIncurred` computed date property

### Changed
- Updated Dolibarr expense report line date decoding/encoding

## [0.54.0] - 2026-07-01

### Added
- Copy method and copying init to Dolibarr stock movement and Dolibarr warehouse

### Changed
- Updated equality to compare all properties for Dolibarr stock movement, common business object and Dolibarr warehouse to align with hashing

## [0.53.0] - 2026-06-29

### Changed
- Updated Dolibarr expense report line to conform to CommonBusinessObjectLine protocol

## [0.52.0] - 2026-06-23

### Changed
- Updated LaReponse article properties

## [0.51.0] - 2026-06-14

### Changed
- Clean extrafields on decode init

## [0.50.0] - 2026-06-12

### Added
- Dolibarr common business object line extrafields

### Changed
- Updated Dolibarr extrafields init for empty array when no extrafields are configured

## [0.49.0] - 2026-06-12

### Added
- Dolibarr intervention user create and user modify IDs

## [0.48.0] - 2026-06-12

### Added
- Dolibarr extrafields param options array var

## [0.47.0] - 2026-06-12

### Changed
- Dolibarr extrafields structure for improved reusability

## [0.46.0] - 2026-05-29

### Added
- Dolibarr extrafield
- Business object extrafield encoding

## [0.45.0] - 2026-05-26

### Changed
- Fixed DolibarrIntervention decoding/encoding

## [0.44.0] - 2026-05-21

### Changed
- Fixed DolibarrIntervention decoding/encoding

## [0.43.0] - 2026-05-21

### Changed
- Fixed DolibarrIntervention decoding/encoding

## [0.42.0] - 2026-05-21

### Changed
- Updated DolibarrIntervention properties

## [0.41.0] - 2026-05-21

### Changed
- Fixed DolibarrIntervention date properties decoding

## [0.40.0] - 2026-05-21

### Changed
- Updated business objects with init and copy from source methods
- Updated intervention and task properties
- Refactored and cleaned code

## [0.39.0] - 2026-05-12

### Changed
- Updated DolibarrExpenseReport date and user properties

## [0.38.0] - 2026-05-12

### Changed
- Updated DolibarrAgendaEvent with init and copy from source methods
- Updated DolibarrAgendaEvent date properties

## [0.37.0] - 2026-05-11

### Changed
- Updated LaReponse article visibility and type properties
- Updated LaReponse article with isPublished property

## [0.36.0] - 2026-05-11

### Changed
- Updated LaReponse article and comment date properties and inits
- Updated LaReponse article and comment with copy method

## [0.35.0] - 2026-04-28

### Added
- Fixed LaReponse article publishToken property type

## [0.34.0] - 2026-04-28

### Fixed
- LaReponse article content property type

## [0.33.0] - 2026-04-27

### Fixed
- LaReponse article and comment protocols

## [0.32.0] - 2026-04-27

### Added
- Dolibarr external LaReponse module user permissions

## [0.31.0] - 2026-04-10

### Added
- Dolibarr document
- Dolibarr payment method

## [0.30.0] - 2026-04-09

### Fixed
- Dolibarr status timestampNowUTC property type

## [0.29.0] - 2026-04-09

### Changed
- Updated Dolibarr status inits

## [0.28.0] - 2026-04-09

### Added
- Dolibarr status
- Dolibarr agenda event type

## [0.27.0] - 2026-04-09

### Added
- Dolibarr category

### Fixed
- DolibarrProductStockWarehouse stockWarehouses property

## [0.26.0] - 2026-04-03

### Added
- Dolibarr payment term

### Changed
- Updated documentation

## [0.25.0] - 2026-04-03

### Added
- Dolibarr external LaReponse module article and comment objects

## [0.24.0] - 2026-04-02

### Added
- Dolibarr country

## [0.23.0] - 2026-04-01

### Fixed
- Missing task status

## [0.22.0] - 2026-04-01

### Fixed
- Missing task status

## [0.21.0] - 2026-04-01

### Fixed
- Task computed status property

## [0.20.0] - 2026-04-01

### Fixed
- Project and task date properties types

## [0.19.0] - 2026-04-01

### Changed
- Updated task properties

## [0.18.0] - 2026-04-01

### Changed
- Updated project properties

## [0.17.0] - 2026-03-31

### Added
- Dolibarr project lead status

### Changed
- Updated project properties

## [0.16.0] - 2026-03-31

### Changed
- Updated project properties
- Updated class documentation

## [0.15.0] - 2026-03-24

### Added
- Dolibarr shipping method and Dolibarr expense report type inits

## [0.14.0] - 2026-03-24

### Added
- Dolibarr shipping method (setup)

### Fixed
- Dolibarr expense report type access control

## [0.13.0] - 2026-03-24

### Added
- Dolibarr expense report type (setup)

### Changed
- Cleaned Intervention lines property

## [0.12.0] - 2026-03-23

### Changed
- Refactored Observable class attribut for non Apple platform compatibility

## [0.11.0] - 2026-03-22

### Changed
- Refactored logging for non Apple platform compatibility

## [0.10.0] - 2026-03-21

### Changed
- Moved SwiftLint to CI

## [0.9.2] - 2026-03-19

### Changed
- Cleaned code

## [0.9.1] - 2026-03-19

### Added
- Class documentation

## [0.9.0] - 2026-03-19

### Changed
- Removed localizations

## [0.8.2] - 2026-03-18

### Fixed
- Target resources

## [0.8.1] - 2026-03-18

### Fixed
- Target resources

## [0.8.0] - 2026-03-18

### Added
- Localization

## [0.7.0] - 2026-03-16

### Added
- Dolibarr object domain enum

### Changed
- Removed UI code from Dolibarr object status and product type

## [0.6.1] - 2026-03-16

### Fixed
- DolibarrObjectStatus foregroundStyle type

## [0.6.0] - 2026-03-16

### Changed
- Updated DolibarrObjectStatus color property to foregroundStyle
- Updated swift tools version to 6.1

## [0.5.0] - 2026-03-15

### Added
- Swift Package Index configuration file

## [0.4.0] - 2026-03-15

### Changed
- Updated swift tools version to 6.0
- Updated platform compatibilities

## [0.3.0] - 2026-03-15

### Added
- CONTRIBUTING guidelines

### Changed
- Updated object documentation
- Updated README

## [0.2.23] - 2026-03-12

### Changed
- Cleaned code

## [0.2.22] - 2026-03-12

### Added
- Task statuses

### Changed
- Cleaned warehouse statuses

## [0.2.21] - 2026-03-12

### Fixed
- Task init

## [0.2.20] - 2026-03-11

### Fixed
- Project date properties

## [0.2.19] - 2026-03-10

### Added
- Project properties

### Fixed
- Order date property
- Cleaned code

## [0.2.18] - 2026-03-09

### Fixed
- Access control

## [0.2.17] - 2026-03-09

### Fixed
- Access control

## [0.2.16] - 2026-03-09

### Fixed
- Access control

## [0.2.15] - 2026-03-09

### Fixed
- Access control

## [0.2.14] - 2026-03-09

### Fixed
- Access control

## [0.2.13] - 2026-03-09

### Changed
- DolibarrUserPermissions inits

## [0.2.12] - 2026-03-09

### Fixed
- Access control

## [0.2.11] - 2026-03-09

### Fixed
- Cleaned code

## [0.2.10] - 2026-03-09

### Added
- Project and task models

## [0.2.9] - 2026-03-09

### Fixed
- Access control
- Cleaned code

## [0.2.8] - 2026-03-09

### Fixed
- Access control

## [0.2.7] - 2026-03-09

### Fixed
- Access control

## [0.2.6] - 2026-03-09

### Fixed
- Access control

## [0.2.5] - 2026-03-09

### Fixed
- Access control

## [0.2.4] - 2026-03-09

### Fixed
- Access control

## [0.2.3] - 2026-03-09

### Fixed
- Access control

## [0.2.2] - 2026-03-09

### Fixed
- Access control

## [0.2.1] - 2026-03-09

### Fixed
- Business object class access control

## [0.2.0] - 2026-03-09

### Added
- Apache license 2.0 file headers

## [0.1.0] - 2026-03-09

Initial version
