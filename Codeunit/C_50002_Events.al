codeunit 50002 Events
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", OnBeforeInsertItemLedgEntry, '', false, false)]
    local procedure "Item Jnl.-Post Line_OnBeforeInsertItemLedgEntry"(var ItemLedgerEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line"; TransferItem: Boolean; OldItemLedgEntry: Record "Item Ledger Entry"; ItemJournalLineOrigin: Record "Item Journal Line")
    begin
        ItemLedgerEntry.Validate("Reason Code", ItemJournalLine."Reason Code");
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tracking Specification", OnAfterInitExpirationDate, '', false, false)]
    local procedure "Tracking Specification_OnAfterInitExpirationDate"(var TrackingSpecification: Record "Tracking Specification")
    var
        Entryexit: Boolean;
        MfgDate: Date;
    begin
        // if TrackingSpecification."Lot No." = '' then exit;
        TrackingSpecification."Manufacturing Date" := 0D;
        CopyMfgDateForLot(TrackingSpecification);
        MfgDate := exitingmfgDate(TrackingSpecification, Entryexit);
        if Entryexit then TrackingSpecification."Manufacturing Date" := MfgDate;
        ///
        if IsReclass(TrackingSpecification) then TrackingSpecification."New Manufacturing Date" := TrackingSpecification."Manufacturing Date";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Management", OnAfterTestExpDateOnTrackingSpecNew, '', false, false)]
    local procedure "Item Tracking Management_OnAfterTestExpDateOnTrackingSpecNew"(var TempTrackingSpecification: Record "Tracking Specification" temporary)
    var
        Text007: Label 'There are multiple Manufacturing  dates registered for lot %1.';
    begin
        if TempTrackingSpecification."New Lot No." = '' then exit;
        TempTrackingSpecification.SetRange("New Lot No.", TempTrackingSpecification."New Lot No.");
        TempTrackingSpecification.SetFilter("New Manufacturing Date", '<>%1', TempTrackingSpecification."New Manufacturing Date");
        if not TempTrackingSpecification.IsEmpty() then Error(Text007, TempTrackingSpecification."New Lot No.");
        TempTrackingSpecification.SetRange("New Lot No.");
        TempTrackingSpecification.SetRange("New Manufacturing Date");
    end;

    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines", OnSelectEntriesOnAfterTransferFields, '', false, false)]
    local procedure "Item Tracking Lines_OnSelectEntriesOnAfterTransferFields"(var TempTrackingSpec: Record "Tracking Specification" temporary; var TrackingSpecification: Record "Tracking Specification")
    begin
        TempTrackingSpec."Manufacturing Date" := TrackingSpecification."Manufacturing Date";
        TempTrackingSpec."New Manufacturing Date" := TrackingSpecification."New Manufacturing Date";
    end;
    //OnAfterTestExpDateOnTrackingSpecNew
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Data Collection", OnCreateEntrySummary2OnBeforeInsertOrModify, '', false, false)]
    local procedure "Item Tracking Data Collection_OnCreateEntrySummary2OnBeforeInsertOrModify"(var TempGlobalEntrySummary: Record "Entry Summary" temporary; TempReservEntry: Record "Reservation Entry" temporary; TrackingSpecification: Record "Tracking Specification")
    var
        ILE: Record "Item Ledger Entry";
    begin
        if not TempReservEntry.Positive then exit;
        if TempReservEntry."Source Type" <> Database::"Item Ledger Entry" then exit;
        //  if not ILE.Get(TempReservEntry."Source Ref. No.") then exit;
        TempGlobalEntrySummary."Manufacturing Date" := TempReservEntry."Manufacturing Date";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Data Collection", OnTransferItemLedgToTempRecOnBeforeInsert, '', false, false)]
    local procedure "Item Tracking Data Collection_OnTransferItemLedgToTempRecOnBeforeInsert"(var TempGlobalReservEntry: Record "Reservation Entry" temporary; ItemLedgerEntry: Record "Item Ledger Entry"; TrackingSpecification: Record "Tracking Specification"; var IsHandled: Boolean)
    begin
        if TempGlobalReservEntry.Positive then TempGlobalReservEntry."Manufacturing Date" := ItemLedgerEntry."Manufacturing Date";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Tracking Data Collection", OnAfterTransferExpDateFromSummary, '', false, false)]
    local procedure "Item Tracking Data Collection_OnAfterTransferExpDateFromSummary"(var TrackingSpecification: Record "Tracking Specification"; var TempEntrySummary: Record "Entry Summary" temporary)
    begin
        if TempEntrySummary."Total Quantity" <> 0 then begin
            TrackingSpecification."Manufacturing Date" := TempEntrySummary."Manufacturing Date";
            if TrackingSpecification.IsReclass() then
                TrackingSpecification."New Manufacturing Date" := TrackingSpecification."Manufacturing Date"
            else
                TrackingSpecification."New Manufacturing Date" := 0D;
        end
        else begin
            TrackingSpecification."Manufacturing Date" := 0D;
            TrackingSpecification."New Manufacturing Date" := 0D;
        end;
    end;

    procedure CopyMfgDateForLot(var TrackingSpecification: Record "Tracking Specification")
    var
        CurrTrackingSpec: Record "Tracking Specification";
    begin
        if TrackingSpecification."Lot No." = '' then exit;
        CurrTrackingSpec.Copy(TrackingSpecification);
        TrackingSpecification.SetFilter(TrackingSpecification."Entry No.", '<>%1', TrackingSpecification."Entry No.");
        TrackingSpecification.SetRange(TrackingSpecification."Item No.", TrackingSpecification."Item No.");
        TrackingSpecification.SetRange(TrackingSpecification."Variant Code", TrackingSpecification."Variant Code");
        TrackingSpecification.SetRange(TrackingSpecification."Lot No.", TrackingSpecification."Lot No.");
        TrackingSpecification.SetRange(TrackingSpecification."Buffer Status", 0);
        if TrackingSpecification.FindFirst() then CurrTrackingSpec."Manufacturing Date" := TrackingSpecification."Manufacturing Date";
        TrackingSpecification.Copy(CurrTrackingSpec);
    end;

    local procedure exitingmfgDate(TrackingSpecification: Record "Tracking Specification"; var EntriesExit: Boolean): Date
    var
        Ile: Record "Item Ledger Entry";
    begin
        EntriesExit := false;
        if TrackingSpecification."Lot No." = '' then exit(0D);
        Ile.Reset();
        Ile.SetRange("Item No.", TrackingSpecification."Item No.");
        Ile.SetRange("Variant Code", TrackingSpecification."Variant Code");
        Ile.SetRange("Lot No.", TrackingSpecification."Lot No.");
        // if TrackingSpecification."Serial No." <> '' then Ile.SetRange("Serial No.", TrackingSpecification."Serial No.");
        if ile.FindSet() then begin
            EntriesExit := true;
            repeat
                if Ile."Manufacturing Date" <> 0D then exit(Ile."Manufacturing Date");
            until Ile.Next() = 0;
        end;
        exit(0D);
    end;

    procedure IsReclass(TrackingSpecification: Record "Tracking Specification"): Boolean
    begin
        exit((TrackingSpecification."Source Type" = Database::"Item Journal Line") and (TrackingSpecification."Source Subtype" = 4));
    end;
    ///1412///////////////////////////////////////////////////
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnCheckExpirationDateOnAfterCalcSumLot', '', false, false)]
    local procedure OnCheckExpirationDateOnAfterCalcSumLot(var SumLot: Decimal; SignFactor: Integer; var TempTrackingSpecification: Record "Tracking Specification" temporary; var SkipNewExpirationDateCheck: Boolean)
    var
        ExistingMfgDate: Date;
        SumOfEntries: Decimal;
    begin
        if (TempTrackingSpecification."New Lot No." = '') and (TempTrackingSpecification."New Manufacturing Date" = 0D) then
            exit;

        GetExistingManufacturingDateFromILE(TempTrackingSpecification, ExistingMfgDate, SumOfEntries);


        if (SumOfEntries > 0) and
           ((SumOfEntries <> SumLot) or (TempTrackingSpecification."New Lot No." <> TempTrackingSpecification."Lot No.") or
            (TempTrackingSpecification."New Package No." <> TempTrackingSpecification."Package No."))
        then
            TempTrackingSpecification.TestField("New Manufacturing Date", ExistingMfgDate);
    end;

    //workingcode.............................................//

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnSetupSplitJnlLineOnAfterCheckExpirationDate', '', false, false)]
    local procedure OnSetupSplitJnlLineOnAfterCheckExpirationDate(var ItemJnlLine2: Record "Item Journal Line"; var TempTrackingSpecification: Record "Tracking Specification" temporary; Item: Record Item)
    var
        ItemTrackingCode: Record "Item Tracking Code";
        ItemTrackingMgt: Codeunit "Item Tracking Management";
        ExistingMfgDate: Date;
        SumOfEntries: Decimal;
        SumLot: Decimal;
        SignFactor: Integer;
    begin
        if Item."Item Tracking Code" <> '' then
            if ItemTrackingCode.Get(Item."Item Tracking Code") and ItemTrackingCode."Use Expiration Dates" then
                exit;

        if ItemJnlLine2."Entry Type" <> ItemJnlLine2."Entry Type"::Transfer then
            exit;

        SignFactor := ItemJnlLine2.Signed(1);
        GetExistingManufacturingDateFromILE(TempTrackingSpecification, ExistingMfgDate, SumOfEntries);

        if TempTrackingSpecification."New Serial No." <> '' then
            SumLot := SignFactor * ItemTrackingMgt.SumNewLotOnTrackingSpec(TempTrackingSpecification)
        else
            SumLot := SignFactor * TempTrackingSpecification."Quantity (Base)";

        if (SumOfEntries > 0) and
           ((SumOfEntries <> SumLot) or (TempTrackingSpecification."New Lot No." <> TempTrackingSpecification."Lot No."))
        then
            TempTrackingSpecification.TestField("New Manufacturing Date", ExistingMfgDate);
    end;
    //workingcode.............................................//
    
    local procedure GetExistingManufacturingDateFromILE(TempTrackingSpecification: Record "Tracking Specification" temporary; var ExistingMfgDate: Date; var SumOfEntries: Decimal)
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
        TargetLotNo: Code[50];
    begin
        ExistingMfgDate := 0D;
        SumOfEntries := 0;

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
        ItemLedgerEntry.SetRange(Open, true);
        ItemLedgerEntry.SetRange(Positive, true);
        ItemLedgerEntry.SetRange("Lot No.", TargetLotNo);

        if ItemLedgerEntry.FindSet() then
            repeat
                SumOfEntries += ItemLedgerEntry."Remaining Quantity";
                if (ExistingMfgDate = 0D) and (ItemLedgerEntry."Manufacturing Date" <> 0D) then
                    ExistingMfgDate := ItemLedgerEntry."Manufacturing Date";
            until ItemLedgerEntry.Next() = 0;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnBeforeInsertSetupTempSplitItemJnlLine', '', false, false)]
    local procedure OnBeforeInsertSetupTempSplitItemJnlLine(var TempTrackingSpecification: Record "Tracking Specification" temporary; var TempItemJournalLine: Record "Item Journal Line" temporary; var PostItemJnlLine: Boolean; var ItemJournalLine2: Record "Item Journal Line"; SignFactor: Integer; FloatingFactor: Decimal)
    begin
        TempItemJournalLine."Manufacturing Date" := TempTrackingSpecification."Manufacturing Date";
        TempItemJournalLine."New Manufacturing Date" := TempTrackingSpecification."New Manufacturing Date";

        if TempItemJournalLine."Manufacturing Date" <> TempItemJournalLine."New Manufacturing Date" then
            PostItemJnlLine := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnInsertTransferEntryOnTransferValues', '', false, false)]
    local procedure OnInsertTransferEntryOnTransferValues(var NewItemLedgerEntry: Record "Item Ledger Entry"; OldItemLedgerEntry: Record "Item Ledger Entry"; ItemLedgerEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line"; var TempItemEntryRelation: Record "Item Entry Relation"; var IsHandled: Boolean)
    begin
        if ItemJournalLine."New Manufacturing Date" <> 0D then
            NewItemLedgerEntry."Manufacturing Date" := ItemJournalLine."New Manufacturing Date"
        else
            NewItemLedgerEntry."Manufacturing Date" := ItemJournalLine."Manufacturing Date";
    end;
    
}

