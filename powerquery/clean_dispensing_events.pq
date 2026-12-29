let
    Source = Csv.Document(
        File.Contents("C:\path\to\dispensing_events.csv"),
        [Delimiter=",", Columns=9, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),

    // Trim text, normalize channel casing, and convert blank strings to null
    CleanedText = Table.TransformColumns(
        PromotedHeaders,
        {
            {"channel", each if _ = null or Text.Trim(_) = "" then null else Text.Proper(Text.Trim(_)), type nullable text}
        }
    ),

    // Enforce typed columns (keep dispensed_dt and reimbursement_gbp nullable)
    TypedRows = Table.TransformColumnTypes(
        CleanedText,
        {
            {"dispense_id", Int64.Type},
            {"branch_id", Int64.Type},
            {"patient_id", Int64.Type},
            {"medicine_id", Int64.Type},
            {"prescribed_dt", type date},
            {"dispensed_dt", type date},
            {"quantity", Int64.Type},
            {"reimbursement_gbp", type number},
            {"channel", type text}
        }
    ),

    // Flag edge cases for auditability instead of silently deleting them
    AddAuditFlags = Table.AddColumn(
        TypedRows,
        "dq_flag",
        each
            if [quantity] = null or [quantity] <= 0 then "Invalid_Qty"
            else if [dispensed_dt] = null then "Pending_Dispense"
            else if [reimbursement_gbp] = null then "Missing_Reimbursement"
            else "OK",
        type text
    ),

    // Add month-start helper for reconciliation
    AddMonthStart = Table.AddColumn(
        AddAuditFlags,
        "dispensed_month_start",
        each if [dispensed_dt] = null then null else Date.StartOfMonth([dispensed_dt]),
        type date
    ),

    // Quarantine invalid quantities into a separate query if needed
    ValidOperationalRows = Table.SelectRows(AddMonthStart, each [dq_flag] <> "Invalid_Qty")
in
    ValidOperationalRows
