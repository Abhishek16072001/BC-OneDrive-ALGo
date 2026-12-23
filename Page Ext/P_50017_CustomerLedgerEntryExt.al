pageextension 50017 CustomerLedgerEntryExt extends "Customer Ledger Entries"
{
    layout
    {
        addafter("Location Code")
        {
            field(Resource; Rec.Resource)
            {
                ApplicationArea = all;
            }
            field("SalespersonCode_"; Rec."Salesperson Code")
            {
                ApplicationArea = all;
            }
            field("RSM Code"; Rec."RSM Code")
            {
                ApplicationArea = all;
            }
            field("NSM Code"; Rec."NSM Code")
            {
                ApplicationArea = all;
            }
            field("Territory Code"; Rec."Territory Code")
            {
                ApplicationArea = all;
            }
            field("Region Code"; Rec."Region Code")
            {
                ApplicationArea = all;
            }
            field("Zone Code"; Rec."Zone Code")
            {
                ApplicationArea = all;
            }


            field("Sales Order Types"; Rec."Sales Order Types")
            {
                ApplicationArea = all;
            }
            field("Return Order Type"; Rec."Return Order Type")
            {
                ApplicationArea = all;
            }
            field("Customer Classification"; Rec."Customer Classification")
            {
                ApplicationArea = all;
            }
        }
    }
}
