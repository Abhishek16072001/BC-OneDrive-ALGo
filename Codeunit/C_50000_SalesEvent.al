codeunit 50000 SalesEvent
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnCopyFromItemOnAfterCheck, '', false, false)]
    local procedure "Sales Line_OnCopyFromItemOnAfterCheck"(var SalesLine: Record "Sales Line"; Item: Record Item)
    begin
        SalesLine."Regulatory Check" := item."Regulatory Check";
        SalesLine."Product Business Line" := item."Product Business Line";
    end;

  

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", OnAfterCopySellToCustomerAddressFieldsFromCustomer, '', false, false)]
    local procedure "Sales Header_OnAfterCopySellToCustomerAddressFieldsFromCustomer"(var SalesHeader: Record "Sales Header"; SellToCustomer: Record Customer; CurrentFieldNo: Integer; var SkipBillToContact: Boolean; var SkipSellToContact: Boolean)
    var
        Salesperson: Record "Salesperson/Purchaser";
    begin
        SalesHeader."Customer Classification" := SellToCustomer."Customer Classification";
        SalesHeader."Customer Type" := SellToCustomer."Customer Type";
        if Salesperson.Get(SellToCustomer."Salesperson Code") then begin
            SalesHeader."NSM Code" := Salesperson."NSM Code";
            SalesHeader."RSM Code" := Salesperson."RSM Code";
            SalesHeader."Zone Code" := Salesperson."Zone Code";
            SalesHeader."Region Code" := Salesperson."Region Code";
            SalesHeader."Territory Code" := Salesperson."Territory Code";

        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnBeforePostSalesDoc, '', false, false)]
    local procedure OnBeforePostSalesDoc(var SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean; PreviewMode: Boolean; var HideProgressWindow: Boolean; var IsHandled: Boolean; var CalledBy: Integer)
    var
        SaleLineRec: Record "Sales Line";
    begin
        SaleLineRec.Reset();
        SaleLineRec.SetRange("Document No.", SalesHeader."No.");
        if SaleLineRec.FindSet() then
            repeat
                if SaleLineRec."Qty. to Ship" <> 0 then
                    if SaleLineRec."Regulatory Check" = true then
                        Error('Invoice Posting is not allowed for Item %1 because Regulatory Check is enabled.', SaleLineRec."Regulatory Check");
            until SaleLineRec.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnAfterAssignHeaderValues', '', false, false)]
    local procedure OnAfterAssignHeaderValues(var SalesLine: Record "Sales Line"; SalesHeader: Record "Sales Header")
    begin
        SalesLine."NSM Code" := SalesHeader."NSM Code";
        SalesLine."RSM Code" := SalesHeader."RSM Code";
        SalesLine."Zone Code" := SalesHeader."Zone Code";
        SalesLine."Region Code" := SalesHeader."Region Code";
        SalesLine."Territory Code" := SalesHeader."Territory Code";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnAfterCopyGenJnlLineFromSalesHeader', '', false, false)]
    local procedure OnAfterCopyGenJnlLineFromSalesHeader(SalesHeader: Record "Sales Header"; var GenJournalLine: Record "Gen. Journal Line")
    begin
        GenJournalLine."NSM Code" := SalesHeader."NSM Code";
        GenJournalLine."RSM Code" := SalesHeader."RSM Code";
        GenJournalLine."Zone Code" := SalesHeader."Zone Code";
        GenJournalLine."Region Code" := SalesHeader."Region Code";
        GenJournalLine."Territory Code" := SalesHeader."Territory Code";
        GenJournalLine."Return Order Type" := SalesHeader."Return Order Type";
        GenJournalLine."Sales Order Types" := SalesHeader."Sales Order Types";
        GenJournalLine."Customer Classification" := SalesHeader."Customer Classification";
        GenJournalLine."Customer Type" := SalesHeader."Customer Type";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Cust. Ledger Entry", 'OnAfterCopyCustLedgerEntryFromGenJnlLine', '', false, false)]
    local procedure OnAfterCopyCustLedgerEntryFromGenJnlLine(var CustLedgerEntry: Record "Cust. Ledger Entry"; GenJournalLine: Record "Gen. Journal Line")
    begin
        CustLedgerEntry."NSM Code" := GenJournalLine."NSM Code";
        CustLedgerEntry."RSM Code" := GenJournalLine."RSM Code";
        CustLedgerEntry."Zone Code" := GenJournalLine."Zone Code";
        CustLedgerEntry."Region Code" := GenJournalLine."Region Code";
        CustLedgerEntry."Territory Code" := GenJournalLine."Territory Code";
        CustLedgerEntry."Return Order Type" := GenJournalLine."Return Order Type";
        CustLedgerEntry."Sales Order Types" := GenJournalLine."Sales Order Types";
        CustLedgerEntry."Customer Classification" := GenJournalLine."Customer Classification";
        CustLedgerEntry."Customer Type" := GenJournalLine."Customer Type";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnSetupSplitJnlLineOnAfterCheckExpirationDate', '', false, false)]
    local procedure OnSetupSplitJnlLineOnAfterCheckExpirationDate(var ItemJnlLine2: Record "Item Journal Line"; var TempTrackingSpecification: Record "Tracking Specification" temporary; Item: Record Item)
    var
        ItemTrackingMgt: Codeunit "Item Tracking Management";
        ExistingMfgDate: Date;
        EntriesExist: Boolean;
        SumOfEntries: Decimal;
        SumLot: Decimal;
        SignFactor: Integer;
        ItemTrackingCode: Record "Item Tracking Code";
        ItemRec: Record Item;
    begin
        if ItemRec.Get(TempTrackingSpecification."Item No.") then;
        if ItemTrackingCode.Get(ItemRec."Item Tracking Code") then begin
            if ItemTrackingCode."Use Expiration Dates" = false then
                exit;
        end;
        SignFactor := ItemJnlLine2.Signed(1);
        GetExistingManufacturingDateFromILE(TempTrackingSpecification, ExistingMfgDate, SumOfEntries, EntriesExist);

        if SignFactor * ItemJnlLine2.Quantity > 0 then begin
            if ItemJnlLine2."Entry Type" <> ItemJnlLine2."Entry Type"::Transfer then begin
                if (not TempTrackingSpecification.Correction) and (TempTrackingSpecification."Appl.-from Item Entry" = 0) then
                    TempTrackingSpecification.TestField("Manufacturing Date");
            end;

            if EntriesExist and (ExistingMfgDate <> 0D) then
                TempTrackingSpecification.TestField("Manufacturing Date", ExistingMfgDate);
        end;

        if (SignFactor * ItemJnlLine2.Quantity <= 0) and (ItemJnlLine2."Entry Type" = ItemJnlLine2."Entry Type"::Transfer) then begin
            if TempTrackingSpecification."New Lot No." <> '' then begin
                if TempTrackingSpecification."New Serial No." <> '' then
                    SumLot := SignFactor * ItemTrackingMgt.SumNewLotOnTrackingSpec(TempTrackingSpecification)
                else
                    SumLot := SignFactor * TempTrackingSpecification."Quantity (Base)";

                if (SumOfEntries > 0) and
                   ((SumOfEntries <> SumLot) or (TempTrackingSpecification."New Lot No." <> TempTrackingSpecification."Lot No."))
                then
                    TempTrackingSpecification.TestField("New Manufacturing Date", ExistingMfgDate);
            end;
        end;
    end;

    local procedure GetExistingManufacturingDateFromILE(TempTrackingSpecification: Record "Tracking Specification" temporary; var ExistingMfgDate: Date; var SumOfEntries: Decimal; var EntriesExist: Boolean)
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
        TargetLotNo: Code[50];
    begin
        ExistingMfgDate := 0D;
        SumOfEntries := 0;
        EntriesExist := false;

        if TempTrackingSpecification."New Lot No." <> '' then
            TargetLotNo := TempTrackingSpecification."New Lot No."
        else
            TargetLotNo := TempTrackingSpecification."Lot No.";

        if TargetLotNo = '' then
            exit;

        ItemLedgerEntry.Reset();
        ItemLedgerEntry.SetCurrentKey("Item No.", Open, "Variant Code", Positive, "Lot No.", "Serial No.");
        ItemLedgerEntry.SetRange("Item No.", TempTrackingSpecification."Item No.");
        ItemLedgerEntry.SetRange("Variant Code", TempTrackingSpecification."Variant Code");
        ItemLedgerEntry.SetRange(Positive, true);
        ItemLedgerEntry.SetRange("Lot No.", TargetLotNo);
        if ItemLedgerEntry.FindSet() then begin
            EntriesExist := true;
            repeat
                if ItemLedgerEntry.Open then
                    SumOfEntries += ItemLedgerEntry."Remaining Quantity";

                if (ExistingMfgDate = 0D) and (ItemLedgerEntry."Manufacturing Date" <> 0D) then
                    ExistingMfgDate := ItemLedgerEntry."Manufacturing Date";
            until ItemLedgerEntry.Next() = 0;
        end;
    end;
    //qutoes delete stop
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Quote to Order", 'OnBeforeDeleteSalesQuote', '', false, false)]
    local procedure OnBeforeDeleteSalesQuote(var QuoteSalesHeader: Record "Sales Header"; var OrderSalesHeader: Record "Sales Header"; var IsHandled: Boolean; var SalesQuoteLine: Record "Sales Line")
 
    begin
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Copy Document Mgt.", 'OnCopySalesInvLinesToDocOnAfterCopyItemLedgEntryTrackingToSalesLine', '', false, false)]
    local procedure OnCopySalesInvLinesToDocOnAfterCopyItemLedgEntryTrackingToSalesLine(ToSalesLine: Record "Sales Line")
    var
        ReservEntry: Record "Reservation Entry";
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        if ToSalesLine.Type <> ToSalesLine.Type::Item then
            exit;

        ReservEntry.Reset();
        ReservEntry.SetRange("Source Type", Database::"Sales Line");
        ReservEntry.SetRange("Source Subtype", ToSalesLine."Document Type".AsInteger());
        ReservEntry.SetRange("Source ID", ToSalesLine."Document No.");
        ReservEntry.SetRange("Source Ref. No.", ToSalesLine."Line No.");

        if ReservEntry.FindSet(true) then
            repeat
                if ReservEntry."Appl.-from Item Entry" <> 0 then begin
                    if ItemLedgEntry.Get(ReservEntry."Appl.-from Item Entry") then
                        if ItemLedgEntry."Manufacturing Date" <> 0D then begin
                            ReservEntry."Manufacturing Date" := ItemLedgEntry."Manufacturing Date";
                            ReservEntry.Modify();
                        end;
                end else if ReservEntry."Lot No." <> '' then begin
                    ItemLedgEntry.Reset();
                    ItemLedgEntry.SetCurrentKey("Item No.", Open, "Variant Code", Positive, "Lot No.", "Serial No.");
                    ItemLedgEntry.SetRange("Item No.", ReservEntry."Item No.");
                    ItemLedgEntry.SetRange("Variant Code", ReservEntry."Variant Code");
                    ItemLedgEntry.SetRange(Positive, true);
                    ItemLedgEntry.SetRange("Lot No.", ReservEntry."Lot No.");
                    if ItemLedgEntry.FindFirst() then
                        if ItemLedgEntry."Manufacturing Date" <> 0D then begin
                            ReservEntry."Manufacturing Date" := ItemLedgEntry."Manufacturing Date";
                            ReservEntry.Modify();
                        end;
                end;
            until ReservEntry.Next() = 0;
    end;
}

