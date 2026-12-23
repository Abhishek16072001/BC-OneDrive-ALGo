pageextension 50045 "Service Item List" extends "Service Item List"
{
    layout
    {
        addafter("Serial No.")
        {
            field("Actual Status"; Rec."Actual Status")
            {
                ApplicationArea = all;
            }
        }
    }
}

