codeunit 50004 ServiceEvent
{
    [EventSubscriber(ObjectType::Table, Database::"Service Item Line", OnAfterAssignItemValues, '', false, false)]
    local procedure OnAfterAssignItemValues(var ServiceItemLine: Record "Service Item Line"; var xServiceItemLine: Record "Service Item Line"; Item: Record Item; ServiceHeader: Record "Service Header"; CurrFieldNo: Integer)
    begin
        ServiceItemLine."Regulatory Check" := item."Regulatory Check";
        ServiceItemLine."Product Business Line" := item."Product Business Line";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Service Header", OnAfterCopyCustomerFields, '', false, false)]
    local procedure "Service Header_OnAfterCopyCustomerFields"(var ServiceHeader: Record "Service Header"; Customer: Record Customer)
    var
        Salesperson: Record Resource;
    begin
        ServiceHeader."Customer Classification" := Customer."Customer Classification";
        ServiceHeader."Customer Type" := Customer."Customer Type";
        if Salesperson.Get(ServiceHeader.Resource) then begin
            ServiceHeader."NSM Code" := Salesperson."NSM Code";
            ServiceHeader."RSM Code" := Salesperson."RSM Code";
            ServiceHeader."Zone Code" := Salesperson."Zone Code";
            ServiceHeader."Region Code" := Salesperson."Region Code";
            ServiceHeader."Territory Code" := Salesperson."Territory Code";

        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Service-Post", OnBeforePostWithLines, '', false, false)]
    local procedure "Service-Post_OnBeforePostWithLines"(var PassedServHeader: Record "Service Header"; var PassedServLine: Record "Service Line"; var PassedShip: Boolean; var PassedConsume: Boolean; var PassedInvoice: Boolean; var PostingDateExists: Boolean; var HideValidationDialog: Boolean; var IsHandled: Boolean; PreviewMode: Boolean; ReplacePostingDate: Boolean; PostingDate: Date; ReplaceDocumentDate: Boolean; SuppressCommit: Boolean)
    var
        ServiceItemLineRec: Record "Service Item Line";
    begin
        ServiceItemLineRec.Reset();
        ServiceItemLineRec.SetRange("Document No.", PassedServHeader."No.");
        if ServiceItemLineRec.FindSet() then
            repeat
                if ServiceItemLineRec."Regulatory Check" = true then
                    Error('Posting is not allowed for Item %1 because Regulatory Check is enabled.', ServiceItemLineRec."Regulatory Check");
            until ServiceItemLineRec.Next() = 0;
    end;



    [EventSubscriber(ObjectType::Table, Database::"Service Item Line", 'OnInsertOnAfterGetServHeader', '', false, false)]
    local procedure OnInsertOnAfterGetServHeader(var ServiceItemLine: Record "Service Item Line"; ServiceHeader: Record "Service Header")
    begin
        ServiceItemLine."NSM Code" := ServiceHeader."NSM Code";
        ServiceItemLine."RSM Code" := ServiceHeader."RSM Code";
        ServiceItemLine."Zone Code" := ServiceHeader."Zone Code";
        ServiceItemLine."Region Code" := ServiceHeader."Region Code";
        ServiceItemLine."Territory Code" := ServiceHeader."Territory Code";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Service Header", OnAfterCopyToGenJnlLine, '', false, false)]
    local procedure "Service Header_OnAfterCopyToGenJnlLine"(var GenJournalLine: Record "Gen. Journal Line"; ServiceHeader: Record "Service Header")
    begin
        GenJournalLine."NSM Code" := ServiceHeader."NSM Code";
        GenJournalLine."RSM Code" := ServiceHeader."RSM Code";
        GenJournalLine."Zone Code" := ServiceHeader."Zone Code";
        GenJournalLine."Region Code" := ServiceHeader."Region Code";
        GenJournalLine."Territory Code" := ServiceHeader."Territory Code";
        GenJournalLine."Return Order Type" := ServiceHeader."Return Order Type";
        GenJournalLine."Sales Order Types" := ServiceHeader."Service Order Types";
        GenJournalLine."Customer Classification" := ServiceHeader."Customer Classification";
        GenJournalLine."Customer Type" := ServiceHeader."Customer Type";
        GenJournalLine.Resource := ServiceHeader.Resource;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Cust. Ledger Entry", 'OnAfterCopyCustLedgerEntryFromGenJnlLine', '', false, false)]
    local procedure OnAfterCopyCustLedgerEntryFromGenJnlLine(var CustLedgerEntry: Record "Cust. Ledger Entry"; GenJournalLine: Record "Gen. Journal Line")
    begin

        CustLedgerEntry."Service Order Types" := GenJournalLine."Service Order Types";
        CustLedgerEntry.Resource := GenJournalLine.Resource;

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Service-Quote to Order", OnBeforeServHeaderDelete, '', false, false)]
    local procedure "Service-Quote to Order_OnBeforeServHeaderDelete"(var ServiceHeader: Record "Service Header"; var SkipDelete: Boolean)
    begin
        SkipDelete := true;
    end;





}
