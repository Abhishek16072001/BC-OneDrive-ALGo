pageextension 50044 "Service Item Card Ext" extends "Service Item Card"
{
    layout
    {
        addlast(General)
        {
            field("Actual Status"; Rec."Actual Status")
            {
                ApplicationArea = all;
            }
        }
    }
}
