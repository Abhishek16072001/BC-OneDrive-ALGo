pageextension 50009 "Posted Purchase Inv Card Ext" extends "Posted Purchase Invoice"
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
            field("PO Type"; Rec."PO Type")
            {
                ApplicationArea = all;
            }
            field("Bill of Entry Reference No."; Rec."Bill of Entry Reference No.")
            {
                ApplicationArea = all;
            }
        }
    }
}
