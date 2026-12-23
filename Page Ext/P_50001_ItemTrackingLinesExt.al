pageextension 50001 "Item Tracking Lines Ext" extends "Item Tracking Lines"
{
    layout
    {
        addafter("Expiration Date")
        {
            field("Manufacturing Date"; Rec."Manufacturing Date")
            {
                ApplicationArea = all;
                Editable = ExpirationDateEditable;
                Visible = ExpirationDateVisible;
                trigger OnValidate()
                begin
                    SyncAndMarkSameLotLinesAsModified();
                    CurrPage.Update();

                end;
            }
            field("New Manufacturing Date"; Rec."New Manufacturing Date")
            {
                ApplicationArea = ItemTracking;
                Editable = NewExpirationDateEditable;
                Visible = NewExpirationDateVisible;
            }
        }
    }
    local procedure SyncAndMarkSameLotLinesAsModified()
    var
        TempTrackingSpec: Record "Tracking Specification" temporary;
        MfgDate: Date;
    begin
        if Rec."Lot No." = '' then
            exit;

        MfgDate := Rec."Manufacturing Date";
        TempTrackingSpec.Copy(Rec);

        Rec.Reset();
        Rec.SetFilter("Entry No.", '<>%1', TempTrackingSpec."Entry No.");
        Rec.SetRange("Item No.", TempTrackingSpec."Item No.");
        Rec.SetRange("Variant Code", TempTrackingSpec."Variant Code");
        Rec.SetRange("Lot No.", TempTrackingSpec."Lot No.");
        Rec.SetRange("Buffer Status", 0);

        if Rec.FindSet() then
            repeat
                Rec."Manufacturing Date" := MfgDate;
                Rec.Modify();

                if TempItemTrackLineModify.Get(Rec."Entry No.") then
                    TempItemTrackLineModify.Delete();

                if TempItemTrackLineInsert.Get(Rec."Entry No.") then begin
                    TempItemTrackLineInsert.TransferFields(Rec);
                    TempItemTrackLineInsert.Modify();
                end else begin
                    TempItemTrackLineModify.TransferFields(Rec);
                    TempItemTrackLineModify.Insert();
                end;
            until Rec.Next() = 0;

        Rec.Copy(TempTrackingSpec);
    end;
}
