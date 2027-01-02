#include "upnpevents.c"

int main(void)
{
    const char callback[] = "http://127.0.0.1:9/";
    assert(event_module.init() == 0);
    const char *sid = upnpevents_addSubscriber(CONTENTDIRECTORY_EVENTURL, callback, strlen(callback), 60);
    assert(sid && !LIST_EMPTY(&notifylist));
    assert(LIST_FIRST(&notifylist)->state == EConnecting);
    assert(upnpevents_removeSubscriber(sid, strlen(sid)) == 0);
    upnpevents_gc();
    assert(LIST_EMPTY(&notifylist));
    assert(event_module.process(&(struct timeval){0}) == 0);
    event_module.fini();
}
