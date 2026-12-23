tableextension 50045 RelationshipMgmtCueExt extends "Relationship Mgmt. Cue"
{
    fields
    {
        field(50000; "Open Opportunities_"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(false),
                                            "Salesperson Code" = field("Salesperson Filter")));
            Caption = 'Open Opportunities';
            ToolTip = 'Specifies open opportunities.';
            FieldClass = FlowField;
        }

        field(50001; "Salesperson Filter"; Code[20])
        {
            Caption = 'Salesperson Filter';
            FieldClass = FlowFilter;
        }
        field(50003; "Opportunities Due in 7 Days_"; Integer)
        {
            CalcFormula = count("Opportunity Entry" where(Active = filter(true),
                                                           "Date Closed" = filter(0D),
                                                           "Estimated Close Date" = field("Due Date Filter"), "Salesperson Code" = field("Salesperson Filter")));
            Caption = 'Opportunities Due in 7 Days';
            ToolTip = 'Specifies opportunities with a due date in seven days or more.';
            FieldClass = FlowField;
        }
        field(50004; "Overdue Opportunities_"; Integer)
        {
            CalcFormula = count("Opportunity Entry" where(Active = filter(true),
                                                           "Date Closed" = filter(0D),
                                                           "Estimated Close Date" = field("Overdue Date Filter"), "Salesperson Code" = field("Salesperson Filter")));
            Caption = 'Overdue Opportunities';
            ToolTip = 'Specifies opportunities that have exceeded the due date.';
            FieldClass = FlowField;
        }
        field(50007; "Closed Opportunities_"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(true), "Salesperson Code" = field("Salesperson Filter")));
            Caption = 'Closed Opportunities';
            ToolTip = 'Specifies opportunities that have been closed.';
            FieldClass = FlowField;
        }
        field(50008; "Approach"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(false),
                                            "Salesperson Code" = field("Salesperson Filter"), "Sales Cycle Code" = filter('AIDINC'), "Current Sales Cycle Stage" = filter(1)));
            Caption = 'Approach Stage';
            ToolTip = 'Specifies open opportunities.';
            FieldClass = FlowField;
        }
        field(50009; "Interview"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(false),
                                            "Salesperson Code" = field("Salesperson Filter"), "Sales Cycle Code" = filter('AIDINC'), "Current Sales Cycle Stage" = filter(2)));
            Caption = 'Interview Stage';
            ToolTip = 'Specifies open opportunities.';
            FieldClass = FlowField;
        }
        field(50010; "Demonstrate"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(false),
                                            "Salesperson Code" = field("Salesperson Filter"), "Sales Cycle Code" = filter('AIDINC'), "Current Sales Cycle Stage" = filter(3)));
            Caption = 'Demonstrate Stage';
            ToolTip = 'Specifies open opportunities.';
            FieldClass = FlowField;
        }
        field(50011; "Val-I-date"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(false),
                                            "Salesperson Code" = field("Salesperson Filter"), "Sales Cycle Code" = filter('AIDINC'), "Current Sales Cycle Stage" = filter(4)));
            Caption = 'Val-I-date Stage';
            ToolTip = 'Specifies open opportunities.';
            FieldClass = FlowField;
        }
        field(50012; "Negotiate"; Integer)
        {
            CalcFormula = count(Opportunity where(Closed = filter(false),
                                            "Salesperson Code" = field("Salesperson Filter"), "Sales Cycle Code" = filter('AIDINC'), "Current Sales Cycle Stage" = filter(4)));
            Caption = 'Negotiate Stage';
            ToolTip = 'Specifies open opportunities.';
            FieldClass = FlowField;
        }



    }
    var
        L: Page "Opportunity List";

}
