pageextension 50041 SaleOrderListExt extends "Sales Order List"
{
    layout
    {
        addafter("Location Code")
        {
            field("NSM Code"; Rec."NSM Code")
            {
                ApplicationArea = all;
            }
            field("RSM Code"; Rec."RSM Code")
            {
                ApplicationArea = all;
            }
            field("Zone Code"; Rec."Zone Code")
            {
                ApplicationArea = all;
            }
            field("Region Code"; Rec."Region Code")
            {
                ApplicationArea = all;
            }
            field("Territory Code"; Rec."Territory Code")
            {
                ApplicationArea = all;
            }
            field("Sales Order Types"; Rec."Sales Order Types")
            {
                ApplicationArea = all;
            }
            field("Customer Classification"; Rec."Customer Classification")
            {
                ApplicationArea = all;
            }
            field("Customer Type"; Rec."Customer Type")
            {
                ApplicationArea = all;
            }
        }
    }
}
