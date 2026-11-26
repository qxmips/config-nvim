return {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    root_markers = { 'Cargo.toml' },
    -- don't start for a loose .rs file outside a Cargo project (it only errors there)
    workspace_required = true,
}
