pageextension 50030 "Service Order SubFrom Ext" extends "Service Order Subform"
{
    layout
    {
        addafter(Description)
        {
            field("Regulatory Check"; Rec."Regulatory Check")
            {
                ApplicationArea = all;
            }
            field("Parent Item"; Rec."Parent Item")
            {
                ApplicationArea = all;
            }
            field("Parent Item Code"; Rec."Parent Item Code")
            {
                ApplicationArea = all;
            }
        }
    }
    actions
    {
        addafter("O&rder")
        {
            action("Update Regulatory Check")
            {
                ApplicationArea = all;
                Image = UpdateDescription;

                trigger OnAction()
                var
                    Item: Record Item;
                    SaleLineRec: Record "Sales Line";
                begin
                    SaleLineRec.Reset();
                    SaleLineRec.SetRange("Document No.", rec."Document No.");
                    if SaleLineRec.FindSet() then begin
                        repeat
                            if item.Get(SaleLineRec."No.") then SaleLineRec."Regulatory Check" := item."Regulatory Check";
                            SaleLineRec.Modify();
                        until SaleLineRec.Next() = 0;
                    end;
                end;
            }
        }
    }
}
