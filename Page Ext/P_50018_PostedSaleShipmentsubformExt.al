pageextension 50018 PostedSaleShipmentsubformExt extends "Posted Sales Shpt. Subform"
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
