page 50002 "Terms & Conditions"
{
    ApplicationArea = All;
    Caption = 'Terms & Conditions';
    PageType = List;
    SourceTable = "Terms & Conditions Master";
    UsageCategory = Lists;
    SourceTableView = where("Line No."=const(0));
    CardPageId = "Terms & Conditions Card";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the value of the Code field.', Comment = '%';
                }
            }
        }
    }
    
}
