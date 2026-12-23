page 50000 "Terms & Conditions Master"
{
    ApplicationArea = All;
    // Caption = 'Terms & Conditions Master';
    PageType = ListPart;
    SourceTable = "Terms & Conditions Master";
    // UsageCategory = Documents;
    AutoSplitKey = true;
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the value of the Code field.', Comment = '%';
                    Editable = false;
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                }
            }
        }
    }
}
