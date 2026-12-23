report 50009 "Service Report"
{
    Caption = 'Service Report';
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/service.rdl';
    dataset
    {
        dataitem(ServiceHeader; "Service Header")
        {
            RequestFilterFields = "No.";

            column(DocNo; "No.") { }
            column(CompanyPicture; CompanyInfo.Picture) { }
            column(CustomerName; Name) { }
            column(JobID; "No.") { }//need to clearity
            column(ContactName; "Contact Name") { }
            column(EmailID; "E-Mail") { }
            column(CustomerAddress; CustAddress) { }
            column(CallReceived; Format("Call Received")) { }
            column(CallAttended; Format("Call Attended")) { }
            column(CallCompleted; Format("Call Completed")) { }
            column(OwnerTravelStart; Format("Owner Engineer Travel Start")) { }
            column(OwnerCallStart; Format("Owner Engineer Call Start")) { }
            column(OwnerCallPauseStart; Format("Owner Engineer Call Pause Start")) { }
            column(OwnerCallPauseEnd; Format("Owner Engineer Call Pause End")) { }
            column(OwnerCallEnd; Format("Owner Engineer Call End")) { }
            column(OwnerTravelEnd; Format("Owner Engineer Travel End")) { }
            column(SupportTravelStart; Format("Support Engineer Travel Start")) { }
            column(SupportCallStart; Format("Support Engineer Call Start")) { }
            column(SupportCallPauseStart; Format("Support Engineer Call Pause Start")) { }
            column(SupportCallPauseEnd; Format("Support Engineer Call Pause End")) { }
            column(SupportCallEnd; Format("Support Engineer Call End")) { }
            column(SupportTravelEnd; Format("Support Engineer Travel End")) { }
            column(ApplicationTraining; "Application Training") { }
            column(BreakdownAMC; "Breakdown AMC") { }
            column(BreakdownCMC; "Breakdown CMC") { }
            column(BreakdownFOC; "Breakdown FOC") { }
            column(BreakdownPaidService; "Breakdown Paid Service") { }
            column(BreakdownWarranty; "Breakdown Warranty") { }
            column(Calibration; "Calibration") { }
            column(DemoSales; "Demo Sales") { }
            column(Dismantling; "Dismantling") { }
            column(Installation; "Installation") { }
            column(NegotiationMeeting; "Negotiation Meeting") { }
            column(OperatorTraining; "Operator Training") { }
            column(PaymentFollowup; "Payment Follow-up") { }
            column(PIRMeeting; "PIR Meeting") { }
            column(Open; "Open") { }
            column(EquipmentNotAvailable; "Equipment Not Available") { }
            column(EquipmentNotDeliveredatSite; "Equipment Not Delivered at Site") { }
            column(EquipmentShortShipped; "Equipment Short Shipped") { }
            column(OpenCallgreaterthan48hrs; "Open Call greater than 48 hrs.") { }
            column(PendingforPO; "Pending for PO") { }
            column(PendingforSpares; "Pending for Spares") { }
            column(PendingforTechnicalSupport; "Pending for Technical Support") { }
            column(Reopen; "Reopen") { }
            column(SiteNotReady; "Site Not Ready") { }
            column(VisitPending; "Visit Pending") { }
            column(Closed; "Closed") { }
            column(NatureOfComplaint; NatureText) { }
            column(ActionTaken; ActionText) { }
            column(Observation; ObservationText) { }
            column(CustomerComment; "Customer's Comments") { }
            column(EngineerComment; "Engineer's Comments") { }

            dataitem(ItemLine; "Service Item Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemTableView = sorting("Document No.", "Line No.");

                column(ItemLineNo; "Line No.") { }
                column(Product; ProductName) { }
                column(Model; Description) { }
                column(SerialNo; "Serial No.") { }

                trigger OnAfterGetRecord()
                var
                    ItemGroup: Record "Service Item Group";
                begin
                    ProductName := "Service Item Group Code";
                    if ItemGroup.Get("Service Item Group Code") then
                        ProductName := ItemGroup.Description;
                end;
            }

            dataitem(ShptLine; "Service Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemTableView = sorting("Document No.", "Line No.") where(Type = const(Item), Quantity = filter(<> 0));

                column(MatLineNo; "Line No.") { }
                column(MatDescription; Description) { }
                column(PartNo; "No.") { }
                column(Qty; Quantity) { }
                column(ChargeType; Format(ServiceHeader."Service Charge Type")) { }
            }

            trigger OnAfterGetRecord()
            begin
                CustAddress := Address + ' ' + "Address 2" + ' ' + City + ' ' + "Post Code";
                NatureText := GetComments("No.", "Service Comment Line Type"::Fault);
                ActionText := GetComments("No.", "Service Comment Line Type"::Resolution);
                ObservationText := GetComments("No.", "Service Comment Line Type"::General);
            end;
        }
    }



    trigger OnPreReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;

    local procedure GetComments(DocNo: Code[20]; CommentType: Enum "Service Comment Line Type") Result: Text
    var
        CommentLine: Record "Service Comment Line";
    begin
        CommentLine.SetRange("Table Name", CommentLine."Table Name"::"Service Shipment Header");
        CommentLine.SetRange("No.", DocNo);
        CommentLine.SetRange(Type, CommentType);
        if CommentLine.FindSet() then
            repeat
                Result += CommentLine.Comment + ' ';
            until CommentLine.Next() = 0;
    end;

    var
        CompanyInfo: Record "Company Information";
        CustAddress: Text;
        ProductName: Text;
        NatureText: Text;
        ActionText: Text;
        ObservationText: Text;
}
