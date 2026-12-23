pageextension 50032 ServiceCrMemoCardExt extends "Service Credit Memo"
{
    layout
    {
        addafter("Salesperson Code")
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

