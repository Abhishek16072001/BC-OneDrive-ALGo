pageextension 50000 "Item Card StriesExt" extends "Item Card"
{
    layout
    {
        addlast(Item)
        {
            field("Regulatory Check"; Rec."Regulatory Check")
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
