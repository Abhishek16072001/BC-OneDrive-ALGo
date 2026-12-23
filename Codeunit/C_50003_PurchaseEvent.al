codeunit 50003 "Purchase Event"
{
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", OnCopyFromItemOnAfterCheck, '', false, false)]
    local procedure OnCopyFromItemOnAfterCheck(var PurchaseLine: Record "Purchase Line"; Item: Record Item; CallingFieldNo: Integer)
    begin
        PurchaseLine."Product Business Line" := item."Product Business Line";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterCopyBuyFromVendorFieldsFromVendor', '', false, false)]
    local procedure OnAfterCopyBuyFromVendorFieldsFromVendor(var PurchaseHeader: Record "Purchase Header"; Vendor: Record Vendor; xPurchaseHeader: Record "Purchase Header")
    begin

        PurchaseHeader."MSME Type" := Vendor."MSME Type";
        PurchaseHeader."MSME No." := Vendor."MSME No.";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", OnAfterCopyGenJnlLineFromPurchHeader, '', false, false)]
    local procedure "Gen. Journal Line_OnAfterCopyGenJnlLineFromPurchHeader"(PurchaseHeader: Record "Purchase Header"; var GenJournalLine: Record "Gen. Journal Line")
    var
        CommentLine: Record "Purch. Comment Line";
        GenJournalNarration: Record "Gen. Journal Narration";
    begin
        GenJournalLine."Bill of Lading" := PurchaseHeader."Bill of Lading";
        GenJournalLine."Airway Bill No." := PurchaseHeader."Airway Bill No.";
        GenJournalLine."MSME No." := PurchaseHeader."MSME No.";
        GenJournalLine."MSME Type" := PurchaseHeader."MSME Type";
        GenJournalLine."Bill of Entry No." := PurchaseHeader."Bill of Entry No.";
        GenJournalLine."Bill of Entry Date" := PurchaseHeader."Bill of Entry Date";
        GenJournalLine."Bill of Entry Value" := PurchaseHeader."Bill of Entry Value";
        GenJournalLine."PO Type" := PurchaseHeader."PO Type";
        GenJournalLine."Bill of Entry Reference No." := PurchaseHeader."Bill of Entry Reference No.";
        //cmmt.............................//
        CommentLine.Reset();
        CommentLine.SetRange("Document Type", PurchaseHeader."Document Type");
        CommentLine.SetRange("No.", PurchaseHeader."No.");
        CommentLine.SetRange("Document Line No.", 0);
        if CommentLine.FindSet() then
            repeat
                GenJournalLine.Comment_ += CommentLine.Comment;
            until CommentLine.Next() = 0;


    end;

    [EventSubscriber(ObjectType::Table, Database::"Vendor Ledger Entry", 'OnAfterCopyVendLedgerEntryFromGenJnlLine', '', false, false)]
    local procedure OnAfterCopyVendLedgerEntryFromGenJnlLine(var VendorLedgerEntry: Record "Vendor Ledger Entry"; GenJournalLine: Record "Gen. Journal Line")
    var
        GenJournalNarration: Record "Gen. Journal Narration";
    begin
        VendorLedgerEntry."Bill of Lading" := GenJournalLine."Bill of Lading";
        VendorLedgerEntry."Airway Bill No." := GenJournalLine."Airway Bill No.";
        VendorLedgerEntry."MSME Type" := GenJournalLine."MSME Type";
        VendorLedgerEntry."MSME No." := GenJournalLine."MSME No.";
        VendorLedgerEntry."Bill of Entry No." := GenJournalLine."Bill of Entry No.";
        VendorLedgerEntry."Bill of Entry Date" := GenJournalLine."Bill of Entry Date";
        VendorLedgerEntry."Bill of Entry Value" := GenJournalLine."Bill of Entry Value";
        VendorLedgerEntry."PO Type" := GenJournalLine."PO Type";
        VendorLedgerEntry."Bill of Entry Reference No." := GenJournalLine."Bill of Entry Reference No.";
        VendorLedgerEntry.Comment := GenJournalLine.Comment_;
        //cmmt/..............................................//
        GenJournalNarration.Reset();
        GenJournalNarration.SetRange("Journal Template Name", GenJournalLine."Journal Template Name");
        GenJournalNarration.SetRange("Journal Batch Name", GenJournalLine."Journal Batch Name");
        GenJournalNarration.SetRange("Document No.", GenJournalLine."Document No.");
        GenJournalNarration.SetRange("Gen. Journal Line No.", 0);
        if GenJournalNarration.FindFirst() then begin
            repeat
                VendorLedgerEntry.Comment += GenJournalNarration.Narration;
            until GenJournalNarration.Next() = 0;
        end;
    end;



}
