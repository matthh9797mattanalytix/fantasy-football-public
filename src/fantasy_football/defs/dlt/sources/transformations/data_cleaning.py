def clean_empty_arrays(event):
    """
    Cleans empty arrays from the event data.

    Args:
        event (dict): A row of the event data containing overrides.

    Returns:
        dict: The cleaned event data with empty arrays replaced by None.
    """
    if 'overrides' in event and event['overrides']:
        overrides = event['overrides'].copy()  # Don't mutate original
        for key in overrides:
            if (
                isinstance(overrides[key], list)
                or (isinstance(overrides[key], dict)
                    and not overrides[key])):
                overrides[key] = None
        if 'element_types' in overrides and overrides['element_types'] == []:
            overrides['element_types'] = None
        event = {**event, 'overrides': overrides}
    return event
