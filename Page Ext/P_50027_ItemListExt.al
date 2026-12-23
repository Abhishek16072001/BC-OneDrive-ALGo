pageextension 50027 ItemListExt extends "Item List"
{
    layout
    {
        addafter(Blocked)
        {
            field("Regulatory Check"; Rec."Regulatory Check")
            {
                ApplicationArea = all;
            }
            field("Product Business Line"; Rec."Product Business Line")
            {
                ApplicationArea = all;
            }
            field("Shortcut Dimension 5 Code"; Rec."Shortcut Dimension 5 Code")
            {
                ApplicationArea = all;
            }
        }
    }
}
