codeunit 50001 ReservationEntry
{
    var
        ManufacturingDate: Date;
        NewManfacDate: Date;

    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines", OnRegisterChangeOnChangeTypeInsertOnBeforeInsertReservEntry, '', false, false)]
    local procedure "Item Tracking Lines_OnRegisterChangeOnChangeTypeInsertOnBeforeInsertReservEntry"(var TrackingSpecification: Record "Tracking Specification"; var OldTrackingSpecification: Record "Tracking Specification"; var NewTrackingSpecification: Record "Tracking Specification"; FormRunMode: Option)
    begin
        ManufacturingDate := NewTrackingSpecification."Manufacturing Date";
        NewManfacDate := NewTrackingSpecification."New Manufacturing Date";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Create Reserv. Entry", OnAfterSetDates, '', false, false)]
    local procedure "Create Reserv. Entry_OnAfterSetDates"(var ReservationEntry: Record "Reservation Entry")
    begin
        ReservationEntry.Validate("Manufacturing Date", ManufacturingDate);
        ReservationEntry.Validate("New Manufacturing Date", NewManfacDate);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Create Reserv. Entry", OnCreateReservEntryExtraFields, '', false, false)]
    local procedure "Create Reserv. Entry_OnCreateReservEntryExtraFields"(var InsertReservEntry: Record "Reservation Entry"; OldTrackingSpecification: Record "Tracking Specification"; NewTrackingSpecification: Record "Tracking Specification")
    begin
        InsertReservEntry.Validate("Manufacturing Date", NewTrackingSpecification."Manufacturing Date");
        InsertReservEntry.Validate("New Manufacturing Date", NewTrackingSpecification."New Manufacturing Date");
    end;

    [EventSubscriber(ObjectType::Table, Database::"Tracking Specification", OnAfterCopyTrackingFromReservEntry, '', false, false)]
    local procedure "Tracking Specification_OnAfterCopyTrackingFromReservEntry"(var TrackingSpecification: Record "Tracking Specification"; ReservEntry: Record "Reservation Entry")
    begin
        TrackingSpecification.Validate("Manufacturing Date", ReservEntry."Manufacturing Date");
        TrackingSpecification.Validate("New Manufacturing Date", ReservEntry."New Manufacturing Date");
    end;

    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines", OnAfterEntriesAreIdentical, '', false, false)]
    local procedure "Item Tracking Lines_OnAfterEntriesAreIdentical"(ReservEntry1: Record "Reservation Entry"; ReservEntry2: Record "Reservation Entry"; var IdenticalArray: array[2] of Boolean)
    begin
        IdenticalArray[2] := IdenticalArray[2] and (ReservEntry1."Manufacturing Date" = ReservEntry2."Manufacturing Date") and (ReservEntry1."New Manufacturing Date" = ReservEntry2."new Manufacturing Date");
        // IdenticalArray[2] := (ReservEntry1."New Manufacturing Date" = ReservEntry2."New Manufacturing Date");
    end;

    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines", OnAfterCopyTrackingSpec, '', false, false)]
    local procedure "Item Tracking Lines_OnAfterCopyTrackingSpec"(var SourceTrackingSpec: Record "Tracking Specification"; var DestTrkgSpec: Record "Tracking Specification")
    begin
        SourceTrackingSpec.Validate("Manufacturing Date", DestTrkgSpec."Manufacturing Date");
        SourceTrackingSpec.Validate("New Manufacturing Date", DestTrkgSpec."New Manufacturing Date");
    end;

    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines", OnAfterMoveFields, '', false, false)]
    local procedure "Item Tracking Lines_OnAfterMoveFields"(var TrkgSpec: Record "Tracking Specification"; var ReservEntry: Record "Reservation Entry")
    begin
        ReservEntry.Validate("Manufacturing Date", TrkgSpec."Manufacturing Date");
        ReservEntry.Validate("New Manufacturing Date", TrkgSpec."New Manufacturing Date");
    end;
    // [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", OnAfterCopyTrackingFromSpec, '', false, false)]
    // local procedure "Item Journal Line_OnAfterCopyTrackingFromSpec"(var ItemJournalLine: Record "Item Journal Line"; TrackingSpecification: Record "Tracking Specification")
    // begin
    //     ItemJournalLine.Validate("Manufacturing Date", TrackingSpecification."Manufacturing Date");
    // end;
    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", OnBeforeInsertSetupTempSplitItemJnlLine, '', false, false)]
    // local procedure "Item Jnl.-Post Line_OnBeforeInsertSetupTempSplitItemJnlLine"(var TempTrackingSpecification: Record "Tracking Specification" temporary; var TempItemJournalLine: Record "Item Journal Line" temporary; var PostItemJnlLine: Boolean; var ItemJournalLine2: Record "Item Journal Line"; SignFactor: Integer; FloatingFactor: Decimal)
    // begin
    //     TempItemJournalLine.Validate("Manufacturing Date", TempTrackingSpecification."Manufacturing Date");
    // end;
    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", OnBeforeInsertItemLedgEntry, '', false, false)]
    // local procedure "Item Jnl.-Post Line_OnBeforeInsertItemLedgEntry"(var ItemLedgerEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line"; TransferItem: Boolean; OldItemLedgEntry: Record "Item Ledger Entry"; ItemJournalLineOrigin: Record "Item Journal Line")
    // begin
    //     ItemLedgerEntry.Validate("Manufacturing Date", ItemJournalLine."Manufacturing Date");
    // end;
    [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnAfterCopyTrackingFromSpec', '', false, false)]
    local procedure "Item Journal Line_OnAfterCopyTrackingFromSpec"(var ItemJournalLine: Record "Item Journal Line"; TrackingSpecification: Record "Tracking Specification")
    begin
        ItemJournalLine.Validate("Manufacturing Date", TrackingSpecification."Manufacturing Date");
        ItemJournalLine.Validate("New Manufacturing Date", TrackingSpecification."New Manufacturing Date");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnBeforeInsertSetupTempSplitItemJnlLine', '', false, false)]
    local procedure "Item Jnl.-Post Line_OnBeforeInsertSetupTempSplitItemJnlLine"(var TempTrackingSpecification: Record "Tracking Specification" temporary; var TempItemJournalLine: Record "Item Journal Line" temporary; var PostItemJnlLine: Boolean; var ItemJournalLine2: Record "Item Journal Line"; SignFactor: Integer; FloatingFactor: Decimal)
    begin
        TempItemJournalLine.Validate("Manufacturing Date", TempTrackingSpecification."Manufacturing Date");
        TempItemJournalLine.Validate("New Manufacturing Date", TempTrackingSpecification."New Manufacturing Date");

        if (TempItemJournalLine."New Manufacturing Date" <> 0D) and
           (TempItemJournalLine."Manufacturing Date" <> TempItemJournalLine."New Manufacturing Date")
        then
            PostItemJnlLine := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnBeforeInsertItemLedgEntry', '', false, false)]
    local procedure "Item Jnl.-Post Line_OnBeforeInsertItemLedgEntry"(var ItemLedgerEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line"; TransferItem: Boolean; OldItemLedgEntry: Record "Item Ledger Entry"; ItemJournalLineOrigin: Record "Item Journal Line")
    var
        ItemRec: Record item;
    begin
        if TransferItem and (ItemJournalLine."New Manufacturing Date" <> 0D) then
            ItemLedgerEntry.Validate("Manufacturing Date", ItemJournalLine."New Manufacturing Date")
        else
            ItemLedgerEntry.Validate("Manufacturing Date", ItemJournalLine."Manufacturing Date");
        //
        if ItemRec.Get(ItemLedgerEntry."Item No.") then
            ItemLedgerEntry."Product Business Line" := ItemRec."Product Business Line";
    end;


}
codeunit 50100 "Mfg Date Whse Flow Mgt"
{
    var
        CurrentMfgDate: Date;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnSetupTempSplitItemJnlLineOnBeforeCalcPostItemJnlLine', '', false, false)]
    local procedure OnSetupTempSplitItemJnlLineOnBeforeCalcPostItemJnlLine(var TempSplitItemJnlLine: Record "Item Journal Line"; TempTrackingSpecification: Record "Tracking Specification")
    begin
        TempSplitItemJnlLine."Manufacturing Date" := TempTrackingSpecification."Manufacturing Date";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnBeforePostLineByEntryType', '', false, false)]
    local procedure OnBeforePostLineByEntryType(var ItemJournalLine: Record "Item Journal Line"; CalledFromAdjustment: Boolean; CalledFromInvtPutawayPick: Boolean)
    begin
        CurrentMfgDate := ItemJournalLine."Manufacturing Date";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Entry", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsertWarehouseEntry(var Rec: Record "Warehouse Entry"; RunTrigger: Boolean)
    var
        ItemLedgEntry: Record "Item Ledger Entry";
        ExistingWhseEntry: Record "Warehouse Entry";
    begin
        if Rec.IsTemporary() then
            exit;

        if Rec."Manufacturing Date" <> 0D then
            exit;

        if (Rec."Lot No." = '') and (Rec."Serial No." = '') then
            exit;

        ItemLedgEntry.Reset();
        ItemLedgEntry.SetRange("Item No.", Rec."Item No.");
        ItemLedgEntry.SetRange("Variant Code", Rec."Variant Code");
        if Rec."Lot No." <> '' then
            ItemLedgEntry.SetRange("Lot No.", Rec."Lot No.");
        if Rec."Serial No." <> '' then
            ItemLedgEntry.SetRange("Serial No.", Rec."Serial No.");
        ItemLedgEntry.SetFilter("Manufacturing Date", '<>%1', 0D);
        if ItemLedgEntry.FindLast() then begin
            Rec."Manufacturing Date" := ItemLedgEntry."Manufacturing Date";
            exit;
        end;

        ExistingWhseEntry.Reset();
        ExistingWhseEntry.SetRange("Item No.", Rec."Item No.");
        ExistingWhseEntry.SetRange("Variant Code", Rec."Variant Code");
        if Rec."Lot No." <> '' then
            ExistingWhseEntry.SetRange("Lot No.", Rec."Lot No.");
        if Rec."Serial No." <> '' then
            ExistingWhseEntry.SetRange("Serial No.", Rec."Serial No.");
        ExistingWhseEntry.SetFilter("Manufacturing Date", '<>%1', 0D);
        if ExistingWhseEntry.FindLast() then
            Rec."Manufacturing Date" := ExistingWhseEntry."Manufacturing Date";
    end;
}