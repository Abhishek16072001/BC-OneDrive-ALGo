pageextension 50033 ServiceOrderCardStriesExt extends "Service Order"
{
    layout
    {
        // modify("Salesperson Code")
        // {
        //     trigger OnAfterValidate()
        //     var
        //         Salesperson: Record "Salesperson/Purchaser";
        //     begin
        //         if Salesperson.Get(rec."Salesperson Code") then begin
        //             rec."NSM Code" := Salesperson."NSM Code";
        //             rec."RSM Code" := Salesperson."RSM Code";
        //             rec."Zone Code" := Salesperson."Zone Code";
        //             rec."Region Code" := Salesperson."Region Code";
        //             rec."Territory Code" := Salesperson."Territory Code";
        //             rec.Modify();
        //         end else begin
        //             rec."NSM Code" := '';
        //             rec."RSM Code" := '';
        //             rec."Zone Code" := '';
        //             rec."Region Code" := '';
        //             rec."Territory Code" := '';

        addafter("Service Order Type")
        {
            // field("Actual Status"; Rec."Actual Status")
            // {
            //     ApplicationArea = all;
            // }
            field(Resource; Rec.Resource)
            {
                ApplicationArea = all;
            }
            field("NSM Code"; Rec."NSM Code")
            {
                ApplicationArea = all;
            }
            field("RSM Code"; Rec."RSM Code")
            {
                ApplicationArea = all;
            }
            field("Zone Code"; Rec."Zone Code")
            {
                ApplicationArea = all;
            }
            field("Region Code"; Rec."Region Code")
            {
                ApplicationArea = all;
            }
            field("Territory Code"; Rec."Territory Code")
            {
                ApplicationArea = all;
            }
            field("Service Order Type_"; Rec."Service Order Types")
            {
                ApplicationArea = all;
                Caption = 'Order Type';
            }
            field("Customer Classification"; Rec."Customer Classification")
            {
                ApplicationArea = all;
            }
            field("Customer Type"; Rec."Customer Type")
            {
                ApplicationArea = all;
            }
            field("Service Charge Type"; Rec."Service Charge Type")
            {
                ApplicationArea = all;
            }
            field("Customer's Comments"; Rec."Customer's Comments")
            {
                ApplicationArea = all;
            }
            field("Engineer's Comments"; Rec."Engineer's Comments")
            {
                ApplicationArea = all;
            }
            field("Call Attended"; Rec."Call Attended")
            {
                ApplicationArea = all;
            }
            field("Call Received"; Rec."Call Received")
            {
                ApplicationArea = all;
            }
            field("Call Completed"; Rec."Call Completed")
            {
                ApplicationArea = all;
            }

        }
        addafter(Invoicing)
        {
            group("Owner Engineer Time")
            {
                Caption = 'Owner Engineer Time';

                field("Owner Engineer Travel Start"; Rec."Owner Engineer Travel Start")
                {
                    ApplicationArea = Service;
                }
                field("Owner Engineer Call Start"; Rec."Owner Engineer Call Start")
                {
                    ApplicationArea = Service;
                }
                field("Owner Engineer Call Pause Start"; Rec."Owner Engineer Call Pause Start")
                {
                    ApplicationArea = Service;
                }
                field("Owner Engineer Call Pause End"; Rec."Owner Engineer Call Pause End")
                {
                    ApplicationArea = Service;
                }
                field("Owner Engineer Call End"; Rec."Owner Engineer Call End")
                {
                    ApplicationArea = Service;
                }
                field("Owner Engineer Travel End"; Rec."Owner Engineer Travel End")
                {
                    ApplicationArea = Service;
                }
            }
            group("Support Engineer Time")
            {
                Caption = 'Support Engineer Time';

                field("Support Engineer Travel Start"; Rec."Support Engineer Travel Start")
                {
                    ApplicationArea = Service;
                }
                field("Support Engineer Call Start"; Rec."Support Engineer Call Start")
                {
                    ApplicationArea = Service;
                }
                field("Support Engineer Call Pause Start"; Rec."Support Engineer Call Pause Start")
                {
                    ApplicationArea = Service;
                }
                field("Support Engineer Call Pause End"; Rec."Support Engineer Call Pause End")
                {
                    ApplicationArea = Service;
                }
                field("Support Engineer Call End"; Rec."Support Engineer Call End")
                {
                    ApplicationArea = Service;
                }
                field("Support Engineer Travel End"; Rec."Support Engineer Travel End")
                {
                    ApplicationArea = Service;
                }
            }
            group("Type of Service")
            {
                Caption = 'Type of Service';

                field("Application Training"; Rec."Application Training")
                {
                    ApplicationArea = Service;
                }
                field("Breakdown AMC"; Rec."Breakdown AMC")
                {
                    ApplicationArea = Service;
                }
                field("Breakdown CMC"; Rec."Breakdown CMC")
                {
                    ApplicationArea = Service;
                }
                field("Breakdown FOC"; Rec."Breakdown FOC")
                {
                    ApplicationArea = Service;
                }
                field("Breakdown Paid Service"; Rec."Breakdown Paid Service")
                {
                    ApplicationArea = Service;
                }
                field("Breakdown Warranty"; Rec."Breakdown Warranty")
                {
                    ApplicationArea = Service;
                }
                field(Calibration; Rec.Calibration)
                {
                    ApplicationArea = Service;
                }
                field("Demo Sales"; Rec."Demo Sales")
                {
                    ApplicationArea = Service;
                }
                field(Dismantling; Rec.Dismantling)
                {
                    ApplicationArea = Service;
                }
                field(Installation; Rec.Installation)
                {
                    ApplicationArea = Service;
                }
                field("Negotiation Meeting"; Rec."Negotiation Meeting")
                {
                    ApplicationArea = Service;
                }
                field("Operator Training"; Rec."Operator Training")
                {
                    ApplicationArea = Service;
                }
                field("Payment Follow-up"; Rec."Payment Follow-up")
                {
                    ApplicationArea = Service;
                }
                field("PIR Meeting"; Rec."PIR Meeting")
                {
                    ApplicationArea = Service;
                }
            }
            group("Call Status")
            {
                Caption = 'Call Status';

                field(Open; Rec.Open)
                {
                    ApplicationArea = Service;
                }
                field("Equipment Not Available"; Rec."Equipment Not Available")
                {
                    ApplicationArea = Service;
                }
                field("Equipment Not Delivered at Site"; Rec."Equipment Not Delivered at Site")
                {
                    ApplicationArea = Service;
                }
                field("Equipment Short Shipped"; Rec."Equipment Short Shipped")
                {
                    ApplicationArea = Service;
                }
                field("Open Call greater than 48 hrs."; Rec."Open Call greater than 48 hrs.")
                {
                    ApplicationArea = Service;
                }
                field("Pending for PO"; Rec."Pending for PO")
                {
                    ApplicationArea = Service;
                }
                field("Pending for Spares"; Rec."Pending for Spares")
                {
                    ApplicationArea = Service;
                }
                field("Pending for Technical Support"; Rec."Pending for Technical Support")
                {
                    ApplicationArea = Service;
                }
                field(Reopen; Rec.Reopen)
                {
                    ApplicationArea = Service;
                }
                field("Site Not Ready"; Rec."Site Not Ready")
                {
                    ApplicationArea = Service;
                }
                field("Visit Pending"; Rec."Visit Pending")
                {
                    ApplicationArea = Service;
                }
                field(Closed; Rec.Closed)
                {
                    ApplicationArea = Service;
                }
            }
        }

    }
    actions
    {
        addafter("O&rder")
        {
            action("Service Form")
            {
                ApplicationArea = all;
                // PromotedCategory = Report;
                // Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    ServiceHeader: Record "Service Header";
                begin

                    ServiceHeader.SetRange("No.", Rec."No.");
                    if ServiceHeader.FindFirst() then begin
                        Report.Run(Report::"Service Report", true, true, ServiceHeader);
                    end;
                end;
            }
            action("Installation Form")
            {
                ApplicationArea = all;
                // PromotedCategory = Report;
                // Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    ServiceHeader: Record "Service Header";
                begin

                    ServiceHeader.SetRange("No.", Rec."No.");
                    if ServiceHeader.FindFirst() then begin
                        Report.Run(Report::"Installation Report Order", true, true, ServiceHeader);
                    end;
                end;
            }
            action("Service Order Acknowledement Form")
            {
                ApplicationArea = all;
                // PromotedCategory = Report;
                // Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    ServiceHeader: Record "Service Header";
                begin

                    ServiceHeader.SetRange("No.", Rec."No.");
                    if ServiceHeader.FindFirst() then begin
                        Report.Run(Report::"Service Order Acknowledgement", true, true, ServiceHeader);
                    end;
                end;
            }
            action("Service Proforma Invoice Form")
            {
                ApplicationArea = all;
                // PromotedCategory = Report;
                // Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    ServiceHeader: Record "Service Header";
                begin

                    ServiceHeader.SetRange("No.", Rec."No.");
                    if ServiceHeader.FindFirst() then begin
                        Report.Run(Report::"STERIS Service Proforma Inv.", true, true, ServiceHeader);
                    end;
                end;
            }
        }
        addafter(Category_Category8)
        {
            group(Forms)
            {
                actionref(ServiceForm_Promoted; "Service Form")
                {

                }
                actionref(InstallationForm_Promoted; "Installation Form")
                {

                }
                actionref(ServiceOrderAcknowledementForm_Promoted; "Service Order Acknowledement Form")
                {

                }
                actionref("ServiceProformaInvoiceForm_Promoted"; "Service Proforma Invoice Form")
                {

                }
            }
        }
    }


}
