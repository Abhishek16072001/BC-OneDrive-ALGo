pageextension 50002 "Item Ledger Entry Ext" extends "Item Ledger Entries"
{
    layout
    {
        addafter("Expiration Date")
        {
            field("Manufacturing Date"; Rec."Manufacturing Date")
            {
                ApplicationArea = all;
            }
            field("Product Business Line"; Rec."Product Business Line")
            {
                ApplicationArea = all;
            }
        }
    }
}
