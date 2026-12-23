pageextension 50024 "Customer CardExt" extends "Customer Card"
{
    layout
    {
        addlast(General)
        {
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
