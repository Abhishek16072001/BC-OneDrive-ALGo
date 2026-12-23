pageextension 50006 "Vendor Card StriesExt" extends "Vendor Card"
{
    layout
    {
        addlast(General)
        {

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
