pageextension 50007 PurcaseInvCardExt extends "Purchase Invoice"
{
    layout
    {
        addlast(General)
        {
            field("Bill of Lading"; Rec."Bill of Lading")
            {
                ApplicationArea = all;
            }
            field("Airway Bill No."; Rec."Airway Bill No.")
            {
                ApplicationArea = all;
            }
            field("Terms & Conditions"; Rec."Terms & Conditions")
            {
                ApplicationArea = all;
            }
            field("Service Order No."; Rec."Service Order No.")
            {
                ApplicationArea = all;
            }
            field("MSME Type"; Rec."MSME Type")
            {
                ApplicationArea = all;
            }
            field("MSME No."; Rec."MSME No.")
            {
                ApplicationArea = all;
            }
            field("PO Type"; Rec."PO Type")
            {
                ApplicationArea = all;
            }

        }
        addafter("Bill of Entry Value")
        {
            field("Bill of Entry Reference No."; Rec."Bill of Entry Reference No.")
            {
                ApplicationArea = all;
            }
        }
    }
}
