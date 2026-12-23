pageextension 50021 VendorLedgerEntryExt extends "Vendor Ledger Entries"
{
    layout
    {
        addafter("Vendor No.")
        {
            field("MSME Type"; Rec."MSME Type")
            {
                ApplicationArea = all;
            }
            field("MSME No."; Rec."MSME No.")
            {
                ApplicationArea = all;
            }
            field("Terms & Conditions"; Rec."Terms & Conditions")
            {
                ApplicationArea = all;
            }
            field("Bill of Lading"; Rec."Bill of Lading")
            {
                ApplicationArea = all;
            }
            field("Airway Bill No."; Rec."Airway Bill No.")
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
            field("Bill of Entry No."; Rec."Bill of Entry No.")
            {
                ApplicationArea = all;
            }
            field("Bill of Entry Date"; Rec."Bill of Entry Date")
            {
                ApplicationArea = all;
            }
            field("Bill of Entry Value"; Rec."Bill of Entry Value")
            {
                ApplicationArea = all;
            }
            field(Comment; Rec.Comment)
            {
                ApplicationArea = all;
            }
        }
    }
}
