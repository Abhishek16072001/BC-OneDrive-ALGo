pageextension 50026 VendorListExt extends "Vendor List"
{
    layout
    {
        addafter("Location Code")
        {
            field("P.A.N. No."; Rec."P.A.N. No.")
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
        }
    }
}
