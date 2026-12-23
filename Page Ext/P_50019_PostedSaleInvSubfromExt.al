pageextension 50019 PostedSaleInvSubfromExt extends "Posted Sales Invoice Subform"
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
}
