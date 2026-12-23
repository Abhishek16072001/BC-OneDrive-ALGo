pageextension 50029 PostedItemTrackingLinesExt extends "Posted Item Tracking Lines"
{
    layout
    {
        addafter("Expiration Date")
        {
            field("Manufacturing Date"; Rec."Manufacturing Date")
            {
                ApplicationArea = all;
            }
        }
    }
}
