pageextension 50025 CustomerListExt extends "Customer List"
{
    layout
    {
        addafter("Phone No.")
        {
            field("P.A.N. No."; Rec."P.A.N. No.") { ApplicationArea = all; }
            field("Customer Type"; Rec."Customer Type")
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
