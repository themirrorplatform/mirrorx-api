import importlib
mods = ['google.ai.generativelanguage', 'google.ai.generativelanguage_v1beta2', 'google.ai.generativelanguage_v1beta']
for m in mods:
    try:
        mod = importlib.import_module(m)
        print(m, 'OK; dir sample:', dir(mod)[:20])
    except Exception as e:
        print(m, 'fail:', e)
